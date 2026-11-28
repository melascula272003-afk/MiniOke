drop policy if exists "Host manages room" on public.rooms;
drop policy if exists "Users can join rooms" on public.room_participants;
drop policy if exists "Host can manage participants" on public.room_participants;
drop policy if exists "Participants view room" on public.rooms;
drop policy if exists "Participants view room participants" on public.room_participants;

create or replace function public.is_room_participant(p_room_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.room_participants
    where room_id = p_room_id
      and user_id = auth.uid()
  );
$$;

revoke all on function public.is_room_participant(uuid) from public, anon;
grant execute on function public.is_room_participant(uuid) to authenticated;

create policy "Participants view room"
  on public.rooms for select
  using (public.is_room_participant(id));

create policy "Participants view room participants"
  on public.room_participants for select
  using (
    public.is_room_participant(room_id)
    or exists (
      select 1
      from public.rooms r
      where r.id = room_participants.room_id and r.host_id = auth.uid()
    )
  );

create policy "Hosts create their own rooms"
  on public.rooms for insert
  with check (auth.uid() = host_id);

create policy "Hosts can read their own rooms"
  on public.rooms for select
  using (auth.uid() = host_id);

create or replace function public.generate_room_code()
returns text
language plpgsql
volatile
set search_path = public, pg_temp
as $$
declare
  chars text := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  code text;
  i int;
begin
  loop
    code := '';
    for i in 1..6 loop
      code := code || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    end loop;
    if not exists (
      select 1 from public.rooms existing_room where existing_room.code = code
    ) then
      return code;
    end if;
  end loop;
end;
$$;

create or replace function public.create_room(
  p_host_id uuid,
  p_song_id text,
  p_type public.room_type,
  p_max_players int,
  p_settings jsonb default '{}'::jsonb
)
returns public.rooms
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_room public.rooms%rowtype;
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null or p_host_id <> v_user_id then
    raise exception 'Authenticated host must match the current user';
  end if;
  if p_max_players < 2 or p_max_players > 4
     or (p_type = 'competitive' and p_max_players <> 2) then
    raise exception 'Invalid room capacity';
  end if;

  insert into public.rooms (
    host_id, song_id, type, max_players, settings
  )
  values (
    v_user_id, p_song_id, p_type, p_max_players, coalesce(p_settings, '{}'::jsonb)
  )
  returning * into v_room;

  insert into public.room_participants (room_id, user_id, slot)
  values (v_room.id, v_user_id, 0);

  return v_room;
end;
$$;

create or replace function public.join_room(p_room_id uuid, p_slot int)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_room public.rooms%rowtype;
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select * into v_room
  from public.rooms
  where id = p_room_id
  for update;

  if not found or v_room.state <> 'waiting' then
    raise exception 'Room is not accepting participants';
  end if;
  if p_slot < 0 or p_slot >= v_room.max_players then
    raise exception 'Invalid room slot';
  end if;
  if exists (
    select 1 from public.room_participants
    where room_id = p_room_id and user_id = v_user_id
  ) then
    return;
  end if;
  if exists (
    select 1 from public.room_participants
    where room_id = p_room_id and slot = p_slot
  ) then
    raise exception 'Room slot is occupied';
  end if;
  if (
    select count(*) from public.room_participants where room_id = p_room_id
  ) >= v_room.max_players then
    raise exception 'Room is full';
  end if;

  insert into public.room_participants (room_id, user_id, slot)
  values (p_room_id, v_user_id, p_slot);
end;
$$;

create or replace function public.set_room_ready(
  p_room_id uuid,
  p_is_ready boolean
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_room_state public.room_state;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;
  select state into v_room_state
  from public.rooms
  where id = p_room_id
  for update;
  if not found or v_room_state <> 'waiting' then
    raise exception 'Room is not accepting ready status changes';
  end if;

  update public.room_participants
  set is_ready = p_is_ready
  where room_id = p_room_id and user_id = v_user_id;

  if not found then
    raise exception 'You are not a participant in this room';
  end if;
end;
$$;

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

  if v_participant_count < 2 or not v_all_ready then
    raise exception 'All participants must be ready before starting';
  end if;

  update public.rooms
  set state = 'singing', started_at = now()
  where id = p_room_id;
end;
$$;

revoke all on function public.join_room(uuid, int) from public, anon;
revoke all on function public.create_room(uuid, text, public.room_type, int, jsonb) from public, anon;
revoke all on function public.set_room_ready(uuid, boolean) from public, anon;
revoke all on function public.start_room(uuid) from public, anon;
grant execute on function public.create_room(uuid, text, public.room_type, int, jsonb) to authenticated;
grant execute on function public.join_room(uuid, int) to authenticated;
grant execute on function public.set_room_ready(uuid, boolean) to authenticated;
grant execute on function public.start_room(uuid) to authenticated;
