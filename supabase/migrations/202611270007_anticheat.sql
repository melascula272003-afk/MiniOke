-- Anti-cheat validation functions
-- These are called by Edge Functions after match completion

-- Replay validation results
create type replay_validation_result as enum ('clean', 'suspicious', 'invalid');

-- Store validation results
create table if not exists public.replay_validations (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches,
  user_id uuid not null references public.profiles,
  result replay_validation_result not null,
  flags jsonb default '[]', -- Array of flag strings
  pitch_analysis jsonb,     -- Detailed analysis
  timing_analysis jsonb,
  validated_at timestamptz default now(),
  unique (match_id, user_id)
);

create index if not exists rv_match_idx on public.replay_validations (match_id);

alter table public.replay_validations enable row level security;
create policy "Participants read validation" on public.replay_validations for select using (
  match_id in (select id from public.matches where player_a = auth.uid() or player_b = auth.uid())
);
create policy "Service role manages validation" on public.replay_validations for all using (auth.role() = 'service_role');

-- Function to validate replay data (called from Edge Function)
create or replace function public.validate_replay(
  p_match_id uuid,
  p_user_id uuid,
  p_pitch_data jsonb,
  p_timing_data jsonb,
  p_device_info jsonb
) returns replay_validation_result language plpgsql as $$
declare
  v_flags text[] := '{}';
  v_result replay_validation_result := 'clean';
  v_match record;
  v_song record;
  v_ref_midi jsonb;
  v_pitch_frames jsonb;
  v_timing_frames jsonb;
  v_avg_confidence numeric;
  v_impossible_transitions int := 0;
  v_silence_ratio numeric;
  v_perfect_pitch_ratio numeric;
  v_score int;
begin
  -- Get match and song info
  select m.*, s.bpm as song_bpm into v_match
  from public.matches m
  join public.songs s on s.id = m.song_id
  where m.id = p_match_id;

  -- Basic sanity checks
  if p_pitch_data is null or jsonb_typeof(p_pitch_data) != 'array' then
    v_flags := array_append(v_flags, 'missing_pitch_data');
    v_result := 'invalid';
    insert into public.replay_validations (match_id, user_id, result, flags)
    values (p_match_id, p_user_id, v_result, v_flags::jsonb);
    return v_result;
  end if;

  v_pitch_frames := p_pitch_data;
  v_timing_frames := p_timing_data;

  -- Check 1: Average confidence threshold
  select avg((frame->>'confidence')::numeric) into v_avg_confidence
  from jsonb_array_elements(v_pitch_frames) frame;
  if v_avg_confidence < 0.3 then
    v_flags := array_append(v_flags, 'low_confidence');
    v_result := 'suspicious';
  end if;

  -- Check 2: Impossible pitch transitions (> 2 octaves in 20ms)
  -- This would require frame-by-frame analysis; simplified here
  select count(*) into v_impossible_transitions
  from (
    select
      (frame->>'hz')::numeric as hz,
      lag((frame->>'hz')::numeric) over (order by (frame->>'t')::numeric) as prev_hz
    from jsonb_array_elements(v_pitch_frames) frame
    where (frame->>'hz')::numeric > 0
  ) t
  where prev_hz is not null
    and (hz / nullif(prev_hz, 0) > 4 or prev_hz / nullif(hz, 0) > 4);

  if v_impossible_transitions > 5 then
    v_flags := array_append(v_flags, 'impossible_transitions');
    v_result := 'suspicious';
  end if;

  -- Check 3: Silence ratio (too much silence = not singing)
  select count(*) filter (where (frame->>'hz')::numeric = 0)::numeric / count(*) into v_silence_ratio
  from jsonb_array_elements(v_pitch_frames) frame;
  if v_silence_ratio > 0.8 then
    v_flags := array_append(v_flags, 'excessive_silence');
    v_result := 'suspicious';
  end if;

  -- Check 4: Perfect pitch ratio (too perfect = auto-tune/pre-recorded)
  select count(*) filter (where (frame->>'confidence')::numeric > 0.95)::numeric /
         nullif(count(*) filter (where (frame->>'hz')::numeric > 0), 0) into v_perfect_pitch_ratio
  from jsonb_array_elements(v_pitch_frames) frame;
  if v_perfect_pitch_ratio > 0.9 then
    v_flags := array_append(v_flags, 'unnaturally_perfect');
    v_result := 'suspicious';
  end if;

  -- Check 5: Score validation (recompute from pitch/timing data)
  -- This would compare against the submitted score
  -- Simplified: just flag if score > 99
  select (s->>'total_score')::int into v_score
  from jsonb_array_elements(
    (select jsonb_agg(row_to_json(s)) from public.scores s where s.match_id = p_match_id and s.user_id = p_user_id)
  ) s;
  if v_score > 99 then
    v_flags := array_append(v_flags, 'perfect_score');
    v_result := 'suspicious';
  end if;

  -- Check 6: Device integrity (root/jailbreak, emulator)
  if (p_device_info->>'is_rooted')::boolean = true
     or (p_device_info->>'is_emulator')::boolean = true then
    v_flags := array_append(v_flags, 'compromised_device');
    v_result := 'suspicious';
  end if;

  -- Store validation result
  insert into public.replay_validations (match_id, user_id, result, flags, pitch_analysis, timing_analysis)
  values (p_match_id, p_user_id, v_result, v_flags::jsonb,
          jsonb_build_object('avg_confidence', v_avg_confidence,
                             'impossible_transitions', v_impossible_transitions,
                             'silence_ratio', v_silence_ratio,
                             'perfect_pitch_ratio', v_perfect_pitch_ratio),
          jsonb_build_object('frame_count', jsonb_array_length(v_timing_frames)))
  on conflict (match_id, user_id) do update set
    result = excluded.result,
    flags = excluded.flags,
    pitch_analysis = excluded.pitch_analysis,
    timing_analysis = excluded.timing_analysis,
    validated_at = now();

  return v_result;
end;
$$;

-- Function to get match integrity status
create or replace function public.get_match_integrity(p_match_id uuid)
returns table (
  user_id uuid,
  username text,
  result replay_validation_result,
  flags text[],
  is_valid boolean
) language plpgsql as $$
begin
  return query
  select
    rv.user_id,
    p.username,
    rv.result,
    rv.flags::text[],
    rv.result = 'clean' as is_valid
  from public.replay_validations rv
  join public.profiles p on p.id = rv.user_id
  where rv.match_id = p_match_id;
end;
$$;

-- Auto-reject suspicious matches (hold results for review)
create or replace function public.auto_review_matches()
returns void language plpgsql as $$
declare
  v_match record;
begin
  for v_match in
    select m.id from public.matches m
    where m.ended_at is not null
      and m.winner_id is null -- not yet processed
      and exists (
        select 1 from public.replay_validations rv
        where rv.match_id = m.id and rv.result in ('suspicious', 'invalid')
      )
  loop
    -- Hold match: don't update MMR, flag for manual review
    update public.matches set
      replay_a_url = m.replay_a_url || '?review=1',
      replay_b_url = m.replay_b_url || '?review=1'
    where id = v_match.id;
  end loop;
end;
$$;