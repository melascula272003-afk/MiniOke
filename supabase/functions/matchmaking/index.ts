// MiniOke - Matchmaking Edge Function
// Deploy: supabase functions deploy matchmaking --no-verify-jwt

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

// Rate limiting: 5 requests per minute per user (matchmaking is more sensitive)
const rateLimitStore = new Map<string, { count: number; resetAt: number }>();
const RATE_LIMIT_WINDOW_MS = 60_000; // 1 minute
const RATE_LIMIT_MAX_REQUESTS = 5;

function checkRateLimit(userId: string): { allowed: boolean; remaining: number; resetAt: number } {
  const now = Date.now();
  const entry = rateLimitStore.get(userId);

  if (!entry || now > entry.resetAt) {
    rateLimitStore.set(userId, { count: 1, resetAt: now + RATE_LIMIT_WINDOW_MS });
    return { allowed: true, remaining: RATE_LIMIT_MAX_REQUESTS - 1, resetAt: now + RATE_LIMIT_WINDOW_MS };
  }

  if (entry.count >= RATE_LIMIT_MAX_REQUESTS) {
    return { allowed: false, remaining: 0, resetAt: entry.resetAt };
  }

  entry.count++;
  return { allowed: true, remaining: RATE_LIMIT_MAX_REQUESTS - entry.count, resetAt: entry.resetAt };
}

interface MatchmakingRequest {
  user_id?: string;
  format: 'bo1' | 'bo3' | 'bo5';
  preferred_genres?: string[];
  max_mmr_diff?: number;
}

interface MatchmakingResponse {
  success: boolean;
  match_id?: string;
  opponent?: {
    id: string;
    username: string;
    rank_tier: string;
    mmr: number;
    avatar_url?: string;
  };
  estimated_wait_ms?: number;
  error?: string;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? Deno.env.get('SUPABASE_PUBLISHABLE_KEY')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Authorization required' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const caller = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user }, error: authError } = await caller.auth.getUser();
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Invalid or expired session' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Rate limiting check
    const rateLimit = checkRateLimit(user.id);
    if (!rateLimit.allowed) {
      return new Response(JSON.stringify({
        error: 'Rate limit exceeded. Please wait before requesting another match.',
        retryAfter: Math.ceil((rateLimit.resetAt - Date.now()) / 1000),
      }), {
        status: 429,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
          'Retry-After': Math.ceil((rateLimit.resetAt - Date.now()) / 1000).toString(),
        },
      });
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey);
    const body: MatchmakingRequest = await req.json();
    const { format = 'bo3', max_mmr_diff = 200 } = body;
    if (body.user_id && body.user_id !== user.id) {
      return new Response(JSON.stringify({ error: 'Caller identity mismatch' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    if (!['bo1', 'bo3', 'bo5'].includes(format)) {
      return new Response(JSON.stringify({ error: 'Missing required fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: rank } = await supabase
      .from('ranks')
      .select('mmr, tier')
      .eq('user_id', user.id)
      .single();

    if (!rank) {
      return new Response(JSON.stringify({ error: 'User profile not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: candidates } = await supabase
      .from('rooms')
      .select('id, host_id, song_id, settings, room_participants(user_id)')
      .eq('type', 'competitive')
      .eq('state', 'waiting')
      .neq('host_id', user.id)
      .limit(20);

    for (const room of candidates ?? []) {
      const participants = (room.room_participants ?? []) as Array<{ user_id: string }>;
      if (participants.length !== 1) continue;
      const opponentId = participants[0].user_id;
      if (opponentId === user.id) continue;
      const { data: opponentRank } = await supabase
        .from('ranks')
        .select('mmr, tier')
        .eq('user_id', opponentId)
        .single();
      if (!opponentRank || Math.abs(opponentRank.mmr - rank.mmr) > max_mmr_diff) continue;

      const { error: joinError } = await caller.rpc('join_room', { p_room_id: room.id, p_slot: 1 });
      if (joinError) continue;

      const { data: season } = await supabase
        .from('seasons')
        .select('id')
        .eq('is_active', true)
        .order('number', { ascending: false })
        .limit(1)
        .single();
      if (!season) throw new Error('No active season');

      const { data: match, error: matchError } = await supabase
        .from('matches')
        .insert({
          room_id: room.id,
          season_id: season.id,
          player_a: room.host_id,
          player_b: user.id,
          song_id: room.song_id,
          format,
          current_round: 1,
          started_at: new Date().toISOString(),
        })
        .select('id')
        .single();
      if (matchError) throw matchError;

      await supabase
        .from('rooms')
        .update({ state: 'countdown' })
        .eq('id', room.id);

      return new Response(JSON.stringify({
        success: true,
        room_id: room.id,
        match_id: match.id,
        opponent: { id: opponentId, rank_tier: opponentRank.tier, mmr: opponentRank.mmr },
      }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    }

    const { data: song } = await supabase
      .from('songs')
      .select('id')
      .limit(1)
      .single();
    if (!song) throw new Error('No songs available');

    const { data: room, error: roomError } = await caller.rpc('create_room', {
      p_host_id: user.id,
      p_song_id: song.id,
      p_type: 'competitive',
      p_max_players: 2,
      p_settings: { format, max_mmr_diff },
    });
    if (roomError) throw roomError;

    return new Response(JSON.stringify({
      success: false,
      room_id: room.id,
      estimated_wait_ms: 30000,
      error: 'Added to matchmaking room',
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });

  } catch (error) {
    console.error('Matchmaking error:', error);
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});