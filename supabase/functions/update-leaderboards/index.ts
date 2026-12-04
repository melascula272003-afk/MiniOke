// MiniOke - Leaderboard Update Edge Function (Service-Role / Cron Only)
// Deploy: supabase functions deploy update-leaderboards --no-verify-jwt

import { createClient } from "npm:@supabase/supabase-js@2";
import { buildCorsHeaders } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  const corsHeaders = buildCorsHeaders(req);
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
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

    // Restrict to service-role / secret-key callers only (prevents public abuse)
    const apiKey = req.headers.get('apikey') ?? '';
    const authHeader = req.headers.get('Authorization') ?? '';
    const bearer = authHeader.replace(/^Bearer\s+/i, '').trim();
    const isAuthorized =
      (apiKey.length > 0 && apiKey === serviceRoleKey) ||
      (bearer.length > 0 && bearer === serviceRoleKey);

    if (!isAuthorized) {
      return new Response(JSON.stringify({ error: 'Forbidden: service role required' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, serviceRoleKey);
    const { error } = await supabase.rpc('refresh_leaderboards');
    if (error) throw error;

    return new Response(JSON.stringify({
      success: true,
      updated: 1,
      failed: 0,
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Leaderboard update error:', error);
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
