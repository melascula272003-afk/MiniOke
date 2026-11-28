-- Room types and states
create type room_type as enum ('casual', 'competitive');
create type room_state as enum ('waiting', 'countdown', 'singing', 'scoring', 'ended');

-- Rooms table
create table if not exists public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text unique not null check (length(code) = 6),
  type room_type not null,
  host_id uuid not null references public.profiles,
  song_id text not null references public.songs,
  max_players int not null default 2 check (max_players between 2 and 4),
  state room_state not null default 'waiting',
  settings jsonb not null default '{}',
  created_at timestamptz default now(),
  started_at timestamptz,
  ended_at timestamptz
);

create index if not exists rooms_code_idx on public.rooms (code);
create index if not exists rooms_host_idx on public.rooms (host_id);
create index if not exists rooms_state_type_idx on public.rooms (state, type);
create index if not exists rooms_created_idx on public.rooms (created_at desc);

-- Room participants
create table if not exists public.room_participants (
  room_id uuid not null references public.rooms on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  slot int not null check (slot >= 0),
  joined_at timestamptz default now(),
  is_ready boolean default false,
  connection_quality text check (connection_quality in ('excellent','good','fair','poor')),
  primary key (room_id, user_id)
);

create index if not exists room_participants_user_idx on public.room_participants (user_id);

-- Matches (competitive only, 1v1)
create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms,
  season_id uuid not null references public.seasons,
  player_a uuid not null references public.profiles,
  player_b uuid not null references public.profiles,
  song_id text not null references public.songs,
  format text not null default 'bo3' check (format in ('bo1','bo3','bo5')),
  current_round int default 1,
  winner_id uuid references public.profiles,
  mmr_delta_a int,
  mmr_delta_b int,
  replay_a_url text,
  replay_b_url text,
  started_at timestamptz,
  ended_at timestamptz
);

create index if not exists matches_player_idx on public.matches (player_a, player_b);
create index if not exists matches_season_idx on public.matches (season_id);
create index if not exists matches_room_idx on public.matches (room_id);
create index if not exists matches_ended_idx on public.matches (ended_at desc);

-- Scores per round
create table if not exists public.scores (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches on delete cascade,
  round int not null,
  user_id uuid not null references public.profiles,
  pitch_accuracy numeric(5,2) check (pitch_accuracy between 0 and 100),
  timing_accuracy numeric(5,2) check (timing_accuracy between 0 and 100),
  stability_bonus numeric(4,2) default 0,
  vibrato_bonus numeric(4,2) default 0,
  total_score int not null check (total_score between 0 and 100),
  pitch_data jsonb,
  timing_data jsonb,
  created_at timestamptz default now()
);

create index if not exists scores_match_round_idx on public.scores (match_id, round);
create index if not exists scores_user_idx on public.scores (user_id);

-- Casual room scores (separate, no MMR impact)
create table if not exists public.casual_scores (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms on delete cascade,
  user_id uuid not null references public.profiles,
  song_id text not null references public.songs,
  pitch_accuracy numeric(5,2),
  timing_accuracy numeric(5,2),
  total_score int,
  pitch_data jsonb,
  created_at timestamptz default now()
);

create index if not exists casual_scores_room_idx on public.casual_scores (room_id);
create index if not exists casual_scores_user_idx on public.casual_scores (user_id);

-- RLS for rooms
alter table public.rooms enable row level security;

create policy "Public read active rooms"
  on public.rooms for select using (state in ('waiting','countdown'));

create policy "Host manages room"
  on public.rooms for all using (auth.uid() = host_id);

create policy "Participants view room"
  on public.rooms for select using (
    id in (select room_id from public.room_participants where user_id = auth.uid())
  );

create policy "Service role manages all rooms"
  on public.rooms for all using (auth.role() = 'service_role');

-- RLS for room_participants
alter table public.room_participants enable row level security;

create policy "Participants view room participants"
  on public.room_participants for select using (
    room_id in (select room_id from public.room_participants where user_id = auth.uid())
    or room_id in (select id from public.rooms where host_id = auth.uid())
  );

create policy "Users can join rooms"
  on public.room_participants for insert with check (auth.uid() = user_id);

create policy "Users can leave rooms"
  on public.room_participants for delete using (auth.uid() = user_id);

create policy "Host can manage participants"
  on public.room_participants for all using (
    room_id in (select id from public.rooms where host_id = auth.uid())
  );

create policy "Service role manages all"
  on public.room_participants for all using (auth.role() = 'service_role');

-- RLS for matches
alter table public.matches enable row level security;

create policy "Participants read match"
  on public.matches for select using (
    auth.uid() in (player_a, player_b)
  );

create policy "Service role manages matches"
  on public.matches for all using (auth.role() = 'service_role');

-- RLS for scores
alter table public.scores enable row level security;

create policy "Match participants read scores"
  on public.scores for select using (
    match_id in (select id from public.matches where player_a = auth.uid() or player_b = auth.uid())
  );

create policy "Service role manages scores"
  on public.scores for all using (auth.role() = 'service_role');

-- RLS for casual_scores
alter table public.casual_scores enable row level security;

create policy "Room participants read casual scores"
  on public.casual_scores for select using (
    room_id in (select room_id from public.room_participants where user_id = auth.uid())
  );

create policy "Service role manages casual scores"
  on public.casual_scores for all using (auth.role() = 'service_role');

-- Function to generate 6-char room code
create or replace function public.generate_room_code()
returns text language plpgsql volatile as $$
declare
  chars text := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  code text := '';
  i int;
begin
  loop
    code := '';
    for i in 1..6 loop
      code := code || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    end loop;
    if not exists (select 1 from public.rooms where code = public.generate_room_code()) then
      return code;
    end if;
  end loop;
end;
$$;

-- Trigger to auto-generate code on insert
create or replace function public.set_room_code()
returns trigger language plpgsql as $$
begin
  if new.code is null or new.code = '' then
    new.code := public.generate_room_code();
  end if;
  return new;
end;
$$;

create trigger rooms_set_code
  before insert on public.rooms
  for each row execute function public.set_room_code();

-- Storage bucket for match replays
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('match-replays', 'match-replays', false, 10485760, array['application/json','application/gzip'])
on conflict (id) do nothing;

create policy "Participants can upload their replay"
  on storage.objects for insert with check (
    bucket_id = 'match-replays' and
    auth.uid()::text = (storage.foldername(name))[3]
  );

create policy "Participants can read their match replays"
  on storage.objects for select using (
    bucket_id = 'match-replays' and
    auth.uid()::text = (storage.foldername(name))[3]
  );

create policy "Service role manages all replays"
  on storage.objects for all using (auth.role() = 'service_role');