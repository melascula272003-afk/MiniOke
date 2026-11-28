-- Rank tiers enum
create type rank_tier as enum (
  'Croak','Hum','Chord','Melody','Crescendo',
  'Forte','Virtuoso','Maestro','Encore'
);

-- Seasons table
create table if not exists public.seasons (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  number int not null unique,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  is_active boolean default false,
  rewards jsonb default '{}',
  created_at timestamptz default now()
);

-- Ranks table
create table if not exists public.ranks (
  user_id uuid primary key references public.profiles on delete cascade,
  tier rank_tier not null default 'Croak',
  division int not null default 3 check (division between 1 and 3),
  mmr int not null default 1000,
  peak_tier rank_tier,
  peak_mmr int,
  season_id uuid references public.seasons,
  placement_remaining int default 5,
  wins int default 0,
  losses int default 0,
  streak int default 0,
  last_match_at timestamptz,
  decay_warning_sent boolean default false,
  updated_at timestamptz default now()
);

create index if not exists ranks_mmr_idx on public.ranks (mmr desc);
create index if not exists ranks_tier_div_idx on public.ranks (tier, division);
create index if not exists ranks_season_idx on public.ranks (season_id);

-- RLS
alter table public.ranks enable row level security;

create policy "Public read ranks"
  on public.ranks for select using (true);

create policy "Self update rank"
  on public.ranks for update using (auth.uid() = user_id);

create policy "Service role manages ranks"
  on public.ranks for all using (auth.role() = 'service_role');

-- Trigger for updated_at
create trigger ranks_updated_at
  before update on public.ranks
  for each row execute function public.handle_updated_at();

-- Insert Season 1 (starts now, 3 months)
insert into public.seasons (name, number, starts_at, ends_at, is_active, rewards)
values (
  'Genesis',
  1,
  now(),
  now() + interval '3 months',
  true,
  '{
    "Croak": {"title": "Tadpole"},
    "Hum": {"title": "Hummingbird"},
    "Chord": {"title": "Chord Master"},
    "Melody": {"title": "Melody Weaver"},
    "Crescendo": {"title": "Rising Star"},
    "Forte": {"title": "Forte"},
    "Virtuoso": {"title": "Virtuoso"},
    "Maestro": {"title": "Maestro"},
    "Encore": {"title": "Encore Legend", "badge": "season1_encore", "avatar_frame": "season1_gold"}
  }'
) on conflict (number) do nothing;

-- Function to get current active season
create or replace function public.get_current_season()
returns uuid language sql stable as $$
  select id from public.seasons where is_active = true order by number desc limit 1;
$$;