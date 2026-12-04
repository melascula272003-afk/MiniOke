// MiniOke - Server-side Score Validation Edge Function
// Deploy: supabase functions deploy validate-score --no-verify-jwt

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

// Rate limiting: 10 requests per minute per user
const rateLimitStore = new Map<string, { count: number; resetAt: number }>();
const RATE_LIMIT_WINDOW_MS = 60_000; // 1 minute
const RATE_LIMIT_MAX_REQUESTS = 10;

function checkRateLimit(userId: string): { allowed: boolean; remaining: number; resetAt: number } {
  const now = Date.now();
  const entry = rateLimitStore.get(userId);

  if (!entry || now > entry.resetAt) {
    // Reset or create new window
    rateLimitStore.set(userId, { count: 1, resetAt: now + RATE_LIMIT_WINDOW_MS });
    return { allowed: true, remaining: RATE_LIMIT_MAX_REQUESTS - 1, resetAt: now + RATE_LIMIT_WINDOW_MS };
  }

  if (entry.count >= RATE_LIMIT_MAX_REQUESTS) {
    return { allowed: false, remaining: 0, resetAt: entry.resetAt };
  }

  entry.count++;
  return { allowed: true, remaining: RATE_LIMIT_MAX_REQUESTS - entry.count, resetAt: entry.resetAt };
}

interface ScoreValidationRequest {
  match_id: string;
  pitch_frames: PitchFrame[];
  song_id: string;
  difficulty: string;
  is_casual?: boolean;
}

interface PitchFrame {
  timestamp: number;
  frequency: number;
  confidence: number;
  target_frequency: number;
}

interface ValidationResult {
  valid: boolean;
  score?: number;
  breakdown?: ScoreBreakdown;
  flags?: string[];
  error?: string;
}

interface ScoreBreakdown {
  pitch_accuracy: number;
  timing_accuracy: number;
  stability: number;
  vibrato: number;
  total: number;
}

serve(async (req) => {
  // Handle CORS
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
    // Initialize authenticated and privileged clients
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
        error: 'Rate limit exceeded. Please wait before submitting another score.',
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

    // Parse request
    const body: ScoreValidationRequest = await req.json();
    const { match_id, pitch_frames, song_id, difficulty, is_casual = false } = body;
    const user_id = user.id;

    // Validate required fields
    if (!match_id || !user_id || !pitch_frames || !song_id) {
      return new Response(JSON.stringify({ error: 'Missing required fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Get song metadata for target notes
    const { data: song } = await supabase
      .from('songs')
      .select('bpm, difficulty, midi_ref_path')
      .eq('id', song_id)
      .maybeSingle();

    // Support casual rooms without requiring a competitive match row
    if (is_casual) {
      const breakdown = calculateScore(pitch_frames, song, difficulty);
      const totalScore = Math.round(
        breakdown.pitch_accuracy * 0.55 +
        breakdown.timing_accuracy * 0.30 +
        breakdown.stability * 0.10 +
        breakdown.vibrato * 0.05
      );
      await supabase.from('casual_scores').insert({
        room_id: match_id,
        user_id,
        song_id,
        pitch_accuracy: breakdown.pitch_accuracy,
        timing_accuracy: breakdown.timing_accuracy,
        total_score: totalScore,
        pitch_data: pitch_frames,
      });
      return new Response(JSON.stringify({
        valid: true,
        score: totalScore,
        breakdown: { ...breakdown, total: totalScore },
      }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Verify match exists and user is participant
    const { data: match, error: matchError } = await supabase
      .from('matches')
      .select('id, player_a, player_b, ended_at, song_id, current_round, format')
      .eq('id', match_id)
      .single();

    if (matchError || !match) {
      return new Response(JSON.stringify({ error: 'Match not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (match.player_a !== user_id && match.player_b !== user_id) {
      return new Response(JSON.stringify({ error: 'Not a participant in this match' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (match.ended_at) {
      return new Response(JSON.stringify({ error: 'Match not in progress' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Run anti-cheat validation
    const flags = validateAntiCheat(pitch_frames, song);

    if (flags.length > 0) {
      const isCritical = flags.some(f => f.includes('impossible') || f.includes('perfect'));
      await supabase.from('replay_validations').upsert({
        match_id,
        user_id,
        result: isCritical ? 'invalid' : 'suspicious',
        flags,
        pitch_analysis: { pitch_frames_count: pitch_frames.length },
        timing_analysis: { frame_count: pitch_frames.length },
        validated_at: new Date().toISOString(),
      }, { onConflict: 'match_id,user_id' });

      // If critical flags, reject score
      if (isCritical) {
        return new Response(JSON.stringify({
          valid: false,
          error: 'Score validation failed: suspicious patterns detected',
          flags,
        }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }
    }

    // Calculate score using server-side logic (mirrors client ScoreEngine)
    const breakdown = calculateScore(pitch_frames, song, difficulty);
    const totalScore = Math.round(
      breakdown.pitch_accuracy * 0.55 +
      breakdown.timing_accuracy * 0.30 +
      breakdown.stability * 0.10 +
      breakdown.vibrato * 0.05
    );

    const round = match.current_round ?? 1;
    const { data: existingScore } = await supabase
      .from('scores')
      .select('id')
      .eq('match_id', match_id)
      .eq('round', round)
      .eq('user_id', user_id)
      .maybeSingle();

    const scorePayload = {
      match_id,
      round,
      user_id,
      pitch_accuracy: breakdown.pitch_accuracy,
      timing_accuracy: breakdown.timing_accuracy,
      stability_bonus: breakdown.stability,
      vibrato_bonus: breakdown.vibrato,
      total_score: totalScore,
      pitch_data: pitch_frames,
    };
    const { error: updateError } = existingScore
      ? await supabase.from('scores').update(scorePayload).eq('id', existingScore.id)
      : await supabase.from('scores').insert(scorePayload);

    if (updateError) {
      throw updateError;
    }

    // Run replay validation AFTER inserting score so validate_replay can read the score row
    await supabase.rpc('validate_replay', {
      p_match_id: match_id,
      p_user_id: user_id,
      p_pitch_data: pitch_frames.map((frame) => ({
        t: frame.timestamp,
        hz: frame.frequency,
        confidence: frame.confidence,
      })),
      p_timing_data: pitch_frames.map((frame, index) => ({
        t: frame.timestamp,
        frame: index,
      })),
      p_device_info: {},
    });

    const { data: roundScores } = await supabase
      .from('scores')
      .select('user_id, total_score')
      .eq('match_id', match_id)
      .eq('round', round);

    const opponentId = match.player_a === user_id ? match.player_b : match.player_a;
    const playerScore = roundScores?.find((score) => score.user_id === user_id)?.total_score;
    const opponentScore = roundScores?.find((score) => score.user_id === opponentId)?.total_score;

    let matchFinished = false;
    let nextRound = round;

    if (playerScore != null && opponentScore != null) {
      const maxRounds = match.format === 'bo5' ? 5 : match.format === 'bo3' ? 3 : 1;
      const roundsToWin = Math.floor(maxRounds / 2) + 1;

      // Tally round wins across all completed rounds for BO1 / BO3 / BO5
      const { data: allScores } = await supabase
        .from('scores')
        .select('round, user_id, total_score')
        .eq('match_id', match_id);

      let winsA = 0;
      let winsB = 0;
      let sumA = 0;
      let sumB = 0;
      for (let r = 1; r <= round; r++) {
        const sA = allScores?.find((s) => s.round === r && s.user_id === match.player_a)?.total_score;
        const sB = allScores?.find((s) => s.round === r && s.user_id === match.player_b)?.total_score;
        if (sA != null && sB != null) {
          sumA += sA;
          sumB += sB;
          if (sA > sB) winsA++;
          else if (sB > sA) winsB++;
        }
      }

      if (winsA >= roundsToWin || winsB >= roundsToWin || round >= maxRounds) {
        matchFinished = true;
        const finalA = winsA !== winsB ? winsA : sumA;
        const finalB = winsA !== winsB ? winsB : sumB;
        const { data: mmrResults } = await supabase.rpc('calculate_match_mmr', {
          p_match_id: match_id,
          p_score_a: finalA,
          p_score_b: finalB,
        });
        const deltaA = Array.isArray(mmrResults)
          ? mmrResults.find((r: any) => r.user_id === match.player_a)?.mmr_delta ?? null
          : null;
        const deltaB = Array.isArray(mmrResults)
          ? mmrResults.find((r: any) => r.user_id === match.player_b)?.mmr_delta ?? null
          : null;
        await supabase
          .from('matches')
          .update({
            winner_id: finalA === finalB ? null : finalA > finalB ? match.player_a : match.player_b,
            mmr_delta_a: deltaA,
            mmr_delta_b: deltaB,
            ended_at: new Date().toISOString(),
          })
          .eq('id', match_id);
        await supabase.rpc('refresh_leaderboards');
      } else {
        // Advance to the next round in BO3/BO5
        nextRound = round + 1;
        await supabase
          .from('matches')
          .update({ current_round: nextRound })
          .eq('id', match_id);
      }
    }

    return new Response(JSON.stringify({
      valid: true,
      score: totalScore,
      breakdown: { ...breakdown, total: totalScore },
      match_finished: matchFinished,
      current_round: nextRound,
      flags: flags.length > 0 ? flags : undefined,
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });

  } catch (error) {
    console.error('Validation error:', error);
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});

// Anti-cheat validation (mirrors client logic)
function validateAntiCheat(frames: PitchFrame[], song: any): string[] {
  const flags: string[] = [];

  if (!frames || frames.length === 0) {
    flags.push('empty_pitch_data');
    return flags;
  }

  // 1. Check for excessive impossible frequency transitions (>1200 cents in >15% of voiced transitions)
  let voicedTransitions = 0;
  let extremeTransitions = 0;
  for (let i = 1; i < frames.length; i++) {
    const prev = frames[i - 1];
    const curr = frames[i];
    if (prev.frequency > 0 && curr.frequency > 0) {
      voicedTransitions++;
      const cents = 1200 * Math.log2(curr.frequency / prev.frequency);
      if (Math.abs(cents) > 1200) {
        extremeTransitions++;
      }
    }
  }
  if (voicedTransitions > 20 && extremeTransitions / voicedTransitions > 0.15) {
    flags.push(`impossible_transitions_${extremeTransitions}`);
  }

  // 2. Check silence ratio (>85% silence = suspicious)
  const voicedFrames = frames.filter(f => f.confidence > 0.3 && f.frequency > 50).length;
  const silenceRatio = 1 - (voicedFrames / frames.length);
  if (silenceRatio > 0.85) {
    flags.push(`high_silence_ratio_${(silenceRatio * 100).toFixed(1)}%`);
  }

  // 3. Check for perfect pitch (all frames within 5 cents - humanly impossible)
  const targetFrames = frames.filter(f => f.target_frequency > 0 && f.frequency > 0);
  if (targetFrames.length > 20) {
    const perfectFrames = targetFrames.filter(f => {
      const cents = 1200 * Math.log2(f.frequency / f.target_frequency);
      return Math.abs(cents) < 5;
    }).length;
    const perfectRatio = perfectFrames / targetFrames.length;
    if (perfectRatio > 0.95) {
      flags.push(`suspicious_perfect_pitch_${(perfectRatio * 100).toFixed(1)}%`);
    }
  }

  // 4. Check frame rate consistency (supports both seconds [0.015-0.25s] and ms [15-250ms])
  if (frames.length > 2) {
    const intervals: number[] = [];
    for (let i = 1; i < frames.length; i++) {
      intervals.push(frames[i].timestamp - frames[i - 1].timestamp);
    }
    const avgInterval = intervals.reduce((a, b) => a + b, 0) / intervals.length;
    const isSecondsUnit = avgInterval > 0 && avgInterval < 1.0;
    const avgMs = isSecondsUnit ? avgInterval * 1000 : avgInterval;
    if (avgMs < 15 || avgMs > 250) {
      flags.push(`abnormal_frame_rate_${avgMs.toFixed(0)}ms`);
    }
  }

  // 5. Check for duplicated frames
  let duplicates = 0;
  for (let i = 1; i < frames.length; i++) {
    if (frames[i].frequency === frames[i - 1].frequency &&
        frames[i].confidence === frames[i - 1].confidence &&
        frames[i].target_frequency === frames[i - 1].target_frequency) {
      duplicates++;
    }
  }
  if (duplicates > frames.length * 0.1) {
    flags.push(`duplicate_frames_${duplicates}`);
  }

  return flags;
}

// Score calculation (mirrors lib/services/score_engine.dart)
function calculateScore(frames: PitchFrame[], song: any, difficulty: string): ScoreBreakdown {
  const targetFrames = frames.filter(f => f.target_frequency > 0 && f.frequency > 0);

  if (targetFrames.length === 0) {
    return { pitch_accuracy: 0, timing_accuracy: 0, stability: 0, vibrato: 0, total: 0 };
  }

  // Pitch Accuracy (0-100)
  let pitchErrorSum = 0;
  let pitchWeightSum = 0;
  for (const f of targetFrames) {
    const cents = Math.abs(1200 * Math.log2(f.frequency / f.target_frequency));
    const weight = f.confidence;
    pitchErrorSum += cents * weight;
    pitchWeightSum += weight;
  }
  const avgPitchError = pitchWeightSum > 0 ? pitchErrorSum / pitchWeightSum : 1200;
  const pitchAccuracy = Math.max(0, 100 - (avgPitchError / 50) * 100);

  // Timing Accuracy (0-100) - simplified
  const timingAccuracy = Math.min(100, frames.length > 10 ? 85 : 50);

  // Stability (0-100) - variance of pitch errors
  const errors = targetFrames.map(f => Math.abs(1200 * Math.log2(f.frequency / f.target_frequency)));
  const meanError = errors.reduce((a, b) => a + b, 0) / errors.length;
  const variance = errors.reduce((sum, e) => sum + Math.pow(e - meanError, 2), 0) / errors.length;
  const stability = Math.max(0, 100 - variance / 10);

  // Vibrato (0-100) - detect periodic frequency modulation
  let vibratoScore = 0;
  if (targetFrames.length > 20) {
    // Simplified: check for regular oscillations
    const freqChanges = targetFrames.slice(1).map((f, i) =>
      Math.abs(f.frequency - targetFrames[i].frequency)
    );
    const avgChange = freqChanges.reduce((a, b) => a + b, 0) / freqChanges.length;
    vibratoScore = Math.min(100, avgChange * 1000); // Heuristic
  }

  return {
    pitch_accuracy: Math.round(pitchAccuracy),
    timing_accuracy: Math.round(timingAccuracy),
    stability: Math.round(stability),
    vibrato: Math.round(vibratoScore),
    total: 0, // Will be calculated by caller
  };
}