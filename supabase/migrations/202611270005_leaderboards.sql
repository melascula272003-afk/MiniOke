-- Leaderboards (materialized, refreshed via cron/function)
create table if not exists public.leaderboards (
  id uuid primary key default gen_random_uuid(),
  season_id uuid not null references public.seasons,
  scope text not null check (scope in ('global','region','friends')),
  scope_value text, -- region code for 'region', user_id for 'friends'
  user_id uuid not null references public.profiles,
  rank_position int not null,
  mmr int not null,
  tier rank_tier not null,
  division int not null,
  updated_at timestamptz default now(),
  unique (season_id, scope, scope_value, user_id)
);

create index if not exists lb_season_scope_rank_idx on public.leaderboards (season_id, scope, scope_value, rank_position);
create index if not exists lb_user_idx on public.leaderboards (user_id);

-- RLS
alter table public.leaderboards enable row level security;

create policy "Public read leaderboards"
  on public.leaderboards for select using (true);

create policy "Service role manages leaderboards"
  on public.leaderboards for all using (auth.role() = 'service_role');

-- Function to refresh leaderboards (called by cron)
create or replace function public.refresh_leaderboards(p_season_id uuid default null)
returns void language plpgsql as $$
declare
  v_season_id uuid := p_season_id;
  v_scope text;
  v_scope_value text;
begin
  -- Use current season if not specified
  if v_season_id is null then
    v_season_id := public.get_current_season();
  end if;

  -- Global leaderboard
  insert into public.leaderboards (season_id, scope, scope_value, user_id, rank_position, mmr, tier, division)
  select
    v_season_id,
    'global',
    null,
    r.user_id,
    row_number() over (order by r.mmr desc),
    r.mmr,
    r.tier,
    r.division
  from public.ranks r
  where r.season_id = v_season_id
  on conflict (season_id, scope, scope_value, user_id) do update set
    rank_position = excluded.rank_position,
    mmr = excluded.mmr,
    tier = excluded.tier,
    division = excluded.division,
    updated_at = now();

  -- Regional leaderboards
  for v_scope_value in select distinct region from public.profiles loop
    insert into public.leaderboards (season_id, scope, scope_value, user_id, rank_position, mmr, tier, division)
    select
      v_season_id,
      'region',
      v_scope_value,
      r.user_id,
      row_number() over (order by r.mmr desc),
      r.mmr,
      r.tier,
      r.division
    from public.ranks r
    join public.profiles p on p.id = r.user_id
    where r.season_id = v_season_id and p.region = v_scope_value
    on conflict (season_id, scope, scope_value, user_id) do update set
      rank_position = excluded.rank_position,
      mmr = excluded.mmr,
      tier = excluded.tier,
      division = excluded.division,
      updated_at = now();
  end loop;

  -- Note: Friends leaderboard is computed on-demand (not materialized)
end;
$$;

-- Function to get user's rank in leaderboard
create or replace function public.get_user_leaderboard_rank(p_user_id uuid, p_season_id uuid default null, p_scope text default 'global', p_scope_value text default null)
returns int language sql stable as $$
  select rank_position
  from public.leaderboards
  where season_id = coalesce(p_season_id, public.get_current_season())
    and scope = p_scope
    and scope_value = coalesce(p_scope_value, (select region from public.profiles where id = p_user_id))
    and user_id = p_user_id;
$$;