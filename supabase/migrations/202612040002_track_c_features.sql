-- MiniOke Track C Features (C4: Expanded Starter Catalog + C5: Friends & Friends Leaderboard)

-- 1. Seed expanded original starter catalog (C4)
insert into public.songs (id, title, artist, genre, language, duration_seconds, cover_color, is_featured, bpm, difficulty)
values
  ('song-007', 'Harana sa Ulap', 'Sining Collective', 'OPM', 'Filipino', 224, 'FF6C4AB6', true, 86, 'normal'),
  ('song-008', 'Neon Manila', 'Kalye Pulse', 'OPM', 'Filipino', 198, 'FF2E86AB', false, 118, 'hard'),
  ('song-009', 'Silver Rain', 'Avery Lin', 'Ballad', 'English', 240, 'FF3D5A80', false, 76, 'normal'),
  ('song-010', 'Electric Heartbeat', 'Nova Drive', 'Pop', 'English', 188, 'FFD94E73', false, 126, 'hard'),
  ('song-011', 'Huling Sayaw ng Gabi', 'Tala & Co.', 'Ballad', 'Filipino', 252, 'FF8D5B4C', false, 74, 'easy'),
  ('song-012', 'Velvet Groove', 'Sloane', 'R&B', 'English', 210, 'FF5C4D7D', false, 94, 'normal'),
  ('song-013', 'Wildfire Skies', 'Red Horizon', 'Rock', 'English', 216, 'FFB5483A', false, 134, 'expert'),
  ('song-014', 'Buhangin at Alon', 'Isla Verde', 'Indie', 'Filipino', 205, 'FF2A7F62', false, 102, 'easy'),
  ('song-015', 'Starlight Encore', 'Celine Park', 'Pop', 'English', 196, 'FF7A5DD6', false, 112, 'normal'),
  ('song-016', 'Gintong Umaga', 'Mabuhay Acoustic', 'OPM', 'Filipino', 230, 'FFC48B3B', false, 90, 'easy')
on conflict (id) do nothing;

-- 2. Friendships table for C5 (Friends & Friends Leaderboard)
create table if not exists public.friendships (
  user_id uuid not null references public.profiles on delete cascade,
  friend_id uuid not null references public.profiles on delete cascade,
  created_at timestamptz default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);

create index if not exists friendships_user_idx on public.friendships (user_id);
alter table public.friendships enable row level security;

drop policy if exists "Users read own friendships" on public.friendships;
create policy "Users read own friendships"
  on public.friendships for select using (auth.uid() = user_id or auth.uid() = friend_id);

drop policy if exists "Users manage own friendships" on public.friendships;
create policy "Users manage own friendships"
  on public.friendships for all using (auth.uid() = user_id);

-- Add friend mutually by username
create or replace function public.add_friend_by_username(p_username text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_friend record;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select id, username, display_name into v_friend
  from public.profiles
  where lower(username) = lower(trim(p_username))
  limit 1;

  if not found then
    raise exception 'No singer found with username "%"', p_username;
  end if;
  if v_friend.id = v_user_id then
    raise exception 'You cannot add yourself as a friend';
  end if;

  insert into public.friendships (user_id, friend_id)
  values (v_user_id, v_friend.id), (v_friend.id, v_user_id)
  on conflict do nothing;

  return jsonb_build_object(
    'id', v_friend.id,
    'username', v_friend.username,
    'display_name', v_friend.display_name
  );
end;
$$;

revoke all on function public.add_friend_by_username(text) from public, anon;
grant execute on function public.add_friend_by_username(text) to authenticated;

-- On-demand Friends Leaderboard RPC
create or replace function public.get_friends_leaderboard(p_season_id uuid default null)
returns table (
  rank_position int,
  user_id uuid,
  username text,
  avatar_url text,
  mmr int,
  tier rank_tier,
  division int
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  with target_season as (
    select coalesce(p_season_id, public.get_current_season()) as sid
  ),
  circle as (
    select auth.uid() as uid
    union
    select friend_id as uid from public.friendships where user_id = auth.uid()
  )
  select
    row_number() over (order by r.mmr desc)::int as rank_position,
    r.user_id,
    p.username,
    p.avatar_url,
    r.mmr,
    r.tier,
    r.division
  from circle c
  join public.ranks r on r.user_id = c.uid
  join public.profiles p on p.id = c.uid
  join target_season ts on r.season_id = ts.sid
  order by r.mmr desc;
$$;

revoke all on function public.get_friends_leaderboard(uuid) from public, anon;
grant execute on function public.get_friends_leaderboard(uuid) to authenticated;
