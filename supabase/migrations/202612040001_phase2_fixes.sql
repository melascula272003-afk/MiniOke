-- MiniOke Phase 2 Fixes (A2, A3): Leaderboard uniqueness, rank lookup, and SECURITY DEFINER maintenance RPCs

-- 1. Deduplicate any existing global leaderboard rows (where scope_value IS NULL)
delete from public.leaderboards a
using public.leaderboards b
where a.id < b.id
  and a.season_id = b.season_id
  and a.scope = b.scope
  and a.scope_value is not distinct from b.scope_value
  and a.user_id = b.user_id;

-- 2. Replace unique constraint with NULLS NOT DISTINCT so ON CONFLICT works for global (NULL scope_value) rows
alter table public.leaderboards
  drop constraint if exists leaderboards_season_id_scope_scope_value_user_id_key;

alter table public.leaderboards
  add constraint leaderboards_season_scope_value_user_unique
  unique nulls not distinct (season_id, scope, scope_value, user_id);

-- 3. Make refresh_leaderboards SECURITY DEFINER and locked down to service_role only
create or replace function public.refresh_leaderboards(p_season_id uuid default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_season_id uuid := p_season_id;
  v_scope_value text;
begin
  if v_season_id is null then
    v_season_id := public.get_current_season();
  end if;
  if v_season_id is null then
    return;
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
  for v_scope_value in select distinct region from public.profiles where region is not null loop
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
end;
$$;

revoke all on function public.refresh_leaderboards(uuid) from public, anon, authenticated;
grant execute on function public.refresh_leaderboards(uuid) to service_role;

-- 4. Make apply_rank_decay SECURITY DEFINER and locked down to service_role only
create or replace function public.apply_rank_decay()
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user record;
begin
  for v_user in
    select user_id, mmr, tier from public.ranks
    where tier in ('Forte','Virtuoso','Maestro','Encore')
      and last_match_at < now() - interval '7 days'
      and decay_warning_sent = false
  loop
    update public.ranks set decay_warning_sent = true where user_id = v_user.user_id;
  end loop;

  update public.ranks set
    mmr = greatest(mmr - 50, 1000),
    tier = public.mmr_to_tier(greatest(mmr - 50, 1000)),
    division = public.mmr_to_division(greatest(mmr - 50, 1000)),
    updated_at = now()
  where tier in ('Forte','Virtuoso','Maestro','Encore')
    and last_match_at < now() - interval '14 days';
end;
$$;

revoke all on function public.apply_rank_decay() from public, anon, authenticated;
grant execute on function public.apply_rank_decay() to service_role;

-- 5. Fix get_user_leaderboard_rank to properly match global (NULL scope_value) vs region
create or replace function public.get_user_leaderboard_rank(
  p_user_id uuid,
  p_season_id uuid default null,
  p_scope text default 'global',
  p_scope_value text default null
)
returns int
language sql
stable
set search_path = public, pg_temp
as $$
  select rank_position
  from public.leaderboards
  where season_id = coalesce(p_season_id, public.get_current_season())
    and scope = p_scope
    and (
      (p_scope = 'global' and scope_value is null)
      or (p_scope <> 'global' and scope_value = coalesce(p_scope_value, (select region from public.profiles where id = p_user_id)))
    )
    and user_id = p_user_id
  limit 1;
$$;
