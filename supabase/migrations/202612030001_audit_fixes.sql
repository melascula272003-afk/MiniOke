-- MiniOke Security, Data Integrity, and Gameplay Audit Fixes

-- 1. SECURITY: Prevent authenticated users from directly mutating their own MMR/tier
drop policy if exists "Self update rank" on public.ranks;

-- 2. Allow room participants to insert their own casual scores
drop policy if exists "Participants insert own casual scores" on public.casual_scores;
create policy "Participants insert own casual scores"
  on public.casual_scores for insert
  with check (
    auth.uid() = user_id
    and public.is_room_participant(room_id)
  );

-- 3. Prevent numeric(4,2) overflow when stability_bonus or vibrato_bonus reaches 100.00
alter table public.scores
  alter column stability_bonus type numeric(5,2),
  alter column vibrato_bonus type numeric(5,2);

-- 4. Keep mmr_to_division consistent with Dart RankTierExt.divisionFromMmr
--    (1 = lowest third -> displays as Division 3; 3 = highest third -> displays as Division 1)
create or replace function public.mmr_to_division(p_mmr int)
returns int language sql immutable as $$
  select case
    when p_mmr >= 6400 then 1 -- Encore has no divisions
    when (greatest(p_mmr, 0) % 800) < 267 then 1
    when (greatest(p_mmr, 0) % 800) < 534 then 2
    else 3
  end;
$$;

-- 5. Fix process_season_end soft-reset formula so it pulls toward 1000 MMR instead of inflating
create or replace function public.process_season_end(p_old_season_id uuid, p_new_season_id uuid)
returns void language plpgsql as $$
begin
  update public.ranks set
    mmr = greatest(800, round(mmr * 0.8 + 200)::int),
    tier = public.mmr_to_tier(greatest(800, round(mmr * 0.8 + 200)::int)),
    division = public.mmr_to_division(greatest(800, round(mmr * 0.8 + 200)::int)),
    season_id = p_new_season_id,
    placement_remaining = 5,
    wins = 0,
    losses = 0,
    streak = 0,
    decay_warning_sent = false,
    updated_at = now()
  where season_id = p_old_season_id;

  update public.glicko_ratings set
    rating = public.mmr_to_glicko(greatest(800, round(public.glicko_to_mmr(rating) * 0.8 + 200)::int)),
    rd = greatest(rd, 200),
    last_updated = now()
  where user_id in (select user_id from public.ranks where season_id = p_new_season_id);

  insert into public.leaderboards_archive
  select *, now() as archived_at from public.leaderboards where season_id = p_old_season_id;

  delete from public.leaderboards where season_id = p_new_season_id;
end;
$$;

-- 6. Fix jsonb -> text[] conversion in get_match_integrity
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
    coalesce(array(select jsonb_array_elements_text(rv.flags)), '{}'::text[]) as flags,
    rv.result = 'clean' as is_valid
  from public.replay_validations rv
  join public.profiles p on p.id = rv.user_id
  where rv.match_id = p_match_id;
end;
$$;

-- 7. Update start_room: allow solo start in casual rooms, and auto-create a match row for competitive rooms
create or replace function public.start_room(p_room_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_room public.rooms%rowtype;
  v_participant_count int;
  v_all_ready boolean;
  v_season_id uuid;
  v_player_b uuid;
  v_format text;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  select * into v_room
  from public.rooms
  where id = p_room_id
  for update;

  if not found then
    raise exception 'Room not found';
  end if;
  if v_room.host_id <> auth.uid() then
    raise exception 'Only the host can start the room';
  end if;
  if v_room.state <> 'waiting' then
    raise exception 'Room has already started';
  end if;

  select count(*), coalesce(bool_and(is_ready or user_id = v_room.host_id), false)
  into v_participant_count, v_all_ready
  from public.room_participants
  where room_id = p_room_id;

  if v_room.type = 'competitive' then
    if v_participant_count < 2 or not v_all_ready then
      raise exception 'Both players must be ready before starting a competitive match';
    end if;

    -- Auto-create competitive match record if not already created by matchmaking
    if not exists (select 1 from public.matches where room_id = p_room_id) then
      v_season_id := public.get_current_season();
      if v_season_id is null then
        raise exception 'No active season found';
      end if;

      select user_id into v_player_b
      from public.room_participants
      where room_id = p_room_id and user_id <> v_room.host_id
      order by slot
      limit 1;

      v_format := case coalesce((v_room.settings->>'bestOf')::int, 3)
        when 1 then 'bo1'
        when 5 then 'bo5'
        else 'bo3'
      end;

      insert into public.matches (
        room_id, season_id, player_a, player_b, song_id, format, current_round, started_at
      )
      values (
        p_room_id, v_season_id, v_room.host_id, v_player_b, v_room.song_id, v_format, 1, now()
      );
    end if;
  else
    if v_participant_count < 1 or not v_all_ready then
      raise exception 'All participants must be ready before starting';
    end if;
  end if;

  update public.rooms
  set state = 'singing', started_at = now()
  where id = p_room_id;
end;
$$;
