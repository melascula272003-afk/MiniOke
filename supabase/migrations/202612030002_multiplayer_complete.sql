-- MiniOke Multiplayer Completeness: Host Transfer on Leave + Abandoned Match Cleanup

-- 1. Clean room leave with automatic host transfer or room closure when empty
create or replace function public.leave_room(p_room_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_room public.rooms%rowtype;
  v_next_host uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select * into v_room
  from public.rooms
  where id = p_room_id
  for update;

  if not found then
    return;
  end if;

  delete from public.room_participants
  where room_id = p_room_id and user_id = v_user_id;

  select user_id into v_next_host
  from public.room_participants
  where room_id = p_room_id
  order by slot asc, joined_at asc
  limit 1;

  if v_next_host is null then
    update public.rooms
    set state = 'ended', ended_at = coalesce(ended_at, now())
    where id = p_room_id;
  elsif v_room.host_id = v_user_id then
    update public.rooms
    set host_id = v_next_host
    where id = p_room_id;
  end if;
end;
$$;

revoke all on function public.leave_room(uuid) from public, anon;
grant execute on function public.leave_room(uuid) to authenticated;

-- 2. Cleanup abandoned matches stuck in progress for > 30 minutes
create or replace function public.forfeit_abandoned_matches()
returns int
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_match record;
  v_score_a int;
  v_score_b int;
  v_closed int := 0;
begin
  for v_match in
    select id, room_id, player_a, player_b
    from public.matches
    where ended_at is null
      and started_at < now() - interval '30 minutes'
  loop
    select max(total_score) into v_score_a
    from public.scores
    where match_id = v_match.id and user_id = v_match.player_a;

    select max(total_score) into v_score_b
    from public.scores
    where match_id = v_match.id and user_id = v_match.player_b;

    if v_score_a is not null and v_score_b is null then
      perform public.calculate_match_mmr(v_match.id, v_score_a, 0);
      update public.matches
      set winner_id = v_match.player_a, ended_at = now()
      where id = v_match.id;
    elsif v_score_b is not null and v_score_a is null then
      perform public.calculate_match_mmr(v_match.id, 0, v_score_b);
      update public.matches
      set winner_id = v_match.player_b, ended_at = now()
      where id = v_match.id;
    else
      update public.matches
      set ended_at = now()
      where id = v_match.id;
    end if;

    update public.rooms
    set state = 'ended', ended_at = coalesce(ended_at, now())
    where id = v_match.room_id;

    v_closed := v_closed + 1;
  end loop;

  return v_closed;
end;
$$;

revoke all on function public.forfeit_abandoned_matches() from public, anon, authenticated;
grant execute on function public.forfeit_abandoned_matches() to service_role;

-- 3. Auto-enable Supabase Realtime replication on multiplayer tables (idempotent)
do $$
begin
  begin
    alter publication supabase_realtime add table public.rooms;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.room_participants;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.matches;
  exception when duplicate_object then null;
  end;
end $$;
