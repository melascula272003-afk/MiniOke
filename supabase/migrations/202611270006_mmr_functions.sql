-- Glicko-2 based MMR calculation (simplified for 1v1)
-- Rating deviation (RD) starts high for new players, decreases with games
-- Volatility (sigma) measures consistency

create table if not exists public.glicko_ratings (
  user_id uuid primary key references public.profiles on delete cascade,
  rating numeric(10,2) not null default 1500, -- Glicko rating (different from MMR)
  rd numeric(10,2) not null default 350,       -- Rating deviation
  sigma numeric(10,4) not null default 0.06,   -- Volatility
  last_updated timestamptz default now(),
  games_played int default 0
);

alter table public.glicko_ratings enable row level security;
create policy "Public read glicko" on public.glicko_ratings for select using (true);
create policy "Service role manages glicko" on public.glicko_ratings for all using (auth.role() = 'service_role');

-- Convert Glicko rating to display MMR (linear mapping)
-- Glicko 1500 ≈ MMR 1000 (Croak III)
-- Glicko 2000 ≈ MMR 3200 (Melody I)
-- Glicko 2500 ≈ MMR 6400 (Encore threshold)
create or replace function public.glicko_to_mmr(p_rating numeric)
returns int language sql immutable as $$
  select greatest(0, least(10000, round(1000 + (p_rating - 1500) * 4.8)::int));
$$;

create or replace function public.mmr_to_glicko(p_mmr int)
returns numeric language sql immutable as $$
  select 1500 + (p_mmr - 1000) / 4.8;
$$;

-- Main MMR calculation function (called after match ends)
create or replace function public.calculate_match_mmr(
  p_match_id uuid,
  p_score_a int,
  p_score_b int
) returns table (
  user_id uuid,
  old_mmr int,
  new_mmr int,
  mmr_delta int,
  new_tier rank_tier,
  new_division int
) language plpgsql as $$
declare
  v_match record;
  v_player_a uuid;
  v_player_b uuid;
  v_season_id uuid;
  v_winner_id uuid;
  v_rating_a numeric;
  v_rating_b numeric;
  v_rd_a numeric;
  v_rd_b numeric;
  v_sigma_a numeric;
  v_sigma_b numeric;
  v_new_rating_a numeric;
  v_new_rating_b numeric;
  v_new_rd_a numeric;
  v_new_rd_b numeric;
  v_new_sigma_a numeric;
  v_new_sigma_b numeric;
  v_mmr_a int;
  v_mmr_b int;
  v_new_mmr_a int;
  v_new_mmr_b int;
  v_tier_a rank_tier;
  v_div_a int;
  v_tier_b rank_tier;
  v_div_b int;
begin
  -- Get match details
  select * into v_match from public.matches where id = p_match_id;
  v_player_a := v_match.player_a;
  v_player_b := v_match.player_b;
  v_season_id := v_match.season_id;

  -- Determine winner
  if p_score_a > p_score_b then
    v_winner_id := v_player_a;
  elsif p_score_b > p_score_a then
    v_winner_id := v_player_b;
  else
    v_winner_id := null; -- draw (shouldn't happen in BO3)
  end if;

  -- Get or create Glicko ratings
  insert into public.glicko_ratings (user_id, rating, rd, sigma, games_played)
  values (v_player_a, 1500, 350, 0.06, 0),
         (v_player_b, 1500, 350, 0.06, 0)
  on conflict (user_id) do nothing;

  select rating, rd, sigma into v_rating_a, v_rd_a, v_sigma_a
  from public.glicko_ratings where user_id = v_player_a;

  select rating, rd, sigma into v_rating_b, v_rd_b, v_sigma_b
  from public.glicko_ratings where user_id = v_player_b;

  -- Glicko-2 update (simplified single-period update)
  -- This is a simplified version; production should use proper Glicko-2 library
  -- For now, use Elo-style with dynamic K-factor based on RD
  declare
    v_k_a numeric := greatest(16, least(32, 350 / nullif(v_rd_a, 0) * 32));
    v_k_b numeric := greatest(16, least(32, 350 / nullif(v_rd_b, 0) * 32));
    v_expected_a numeric := 1 / (1 + power(10, (v_rating_b - v_rating_a) / 400));
    v_expected_b numeric := 1 / (1 + power(10, (v_rating_a - v_rating_b) / 400));
    v_score_a numeric := case when v_winner_id = v_player_a then 1
                              when v_winner_id is null then 0.5 else 0 end;
    v_score_b numeric := case when v_winner_id = v_player_b then 1
                              when v_winner_id is null then 0.5 else 0 end;
  begin
    v_new_rating_a := v_rating_a + v_k_a * (v_score_a - v_expected_a);
    v_new_rating_b := v_rating_b + v_k_b * (v_score_b - v_expected_b);

    -- RD decreases after game, increases with inactivity (handled by cron)
    v_new_rd_a := sqrt(v_rd_a * v_rd_a - v_rd_a * v_rd_a * v_rd_a / (v_rd_a * v_rd_a + 350 * 350) + v_sigma_a * v_sigma_a);
    v_new_rd_b := sqrt(v_rd_b * v_rd_b - v_rd_b * v_rd_b * v_rd_b / (v_rd_b * v_rd_b + 350 * 350) + v_sigma_b * v_sigma_b);

    -- Clamp RD
    v_new_rd_a := least(350, greatest(50, v_new_rd_a));
    v_new_rd_b := least(350, greatest(50, v_new_rd_b));

    -- Update Glicko ratings
    update public.glicko_ratings set
      rating = v_new_rating_a,
      rd = v_new_rd_a,
      games_played = games_played + 1,
      last_updated = now()
    where user_id = v_player_a;

    update public.glicko_ratings set
      rating = v_new_rating_b,
      rd = v_new_rd_b,
      games_played = games_played + 1,
      last_updated = now()
    where user_id = v_player_b;

    -- Convert to MMR
    v_mmr_a := public.glicko_to_mmr(v_rating_a);
    v_mmr_b := public.glicko_to_mmr(v_rating_b);
    v_new_mmr_a := public.glicko_to_mmr(v_new_rating_a);
    v_new_mmr_b := public.glicko_to_mmr(v_new_rating_b);
  end;

  -- Calculate tier/division from new MMR
  v_tier_a := public.mmr_to_tier(v_new_mmr_a);
  v_div_a := public.mmr_to_division(v_new_mmr_a);
  v_tier_b := public.mmr_to_tier(v_new_mmr_b);
  v_div_b := public.mmr_to_division(v_new_mmr_b);

  -- Update ranks table
  update public.ranks set
    mmr = v_new_mmr_a,
    tier = v_tier_a,
    division = v_div_a,
    peak_mmr = greatest(peak_mmr, v_new_mmr_a),
    peak_tier = greatest(peak_tier, v_tier_a),
    wins = wins + case when v_winner_id = v_player_a then 1 else 0 end,
    losses = losses + case when v_winner_id = v_player_b then 1 else 0 end,
    streak = case
      when v_winner_id = v_player_a then greatest(streak, 0) + 1
      when v_winner_id = v_player_b then least(streak, 0) - 1
      else streak
    end,
    last_match_at = now(),
    placement_remaining = greatest(0, placement_remaining - 1),
    updated_at = now()
  where user_id = v_player_a;

  update public.ranks set
    mmr = v_new_mmr_b,
    tier = v_tier_b,
    division = v_div_b,
    peak_mmr = greatest(peak_mmr, v_new_mmr_b),
    peak_tier = greatest(peak_tier, v_tier_b),
    wins = wins + case when v_winner_id = v_player_b then 1 else 0 end,
    losses = losses + case when v_winner_id = v_player_a then 1 else 0 end,
    streak = case
      when v_winner_id = v_player_b then greatest(streak, 0) + 1
      when v_winner_id = v_player_a then least(streak, 0) - 1
      else streak
    end,
    last_match_at = now(),
    placement_remaining = greatest(0, placement_remaining - 1),
    updated_at = now()
  where user_id = v_player_b;

  -- Return results
  return query
  select v_player_a, v_mmr_a, v_new_mmr_a, v_new_mmr_a - v_mmr_a, v_tier_a, v_div_a
  union all
  select v_player_b, v_mmr_b, v_new_mmr_b, v_new_mmr_b - v_mmr_b, v_tier_b, v_div_b;
end;
$$;

-- Helper: MMR to tier
create or replace function public.mmr_to_tier(p_mmr int)
returns rank_tier language sql immutable as $$
  select case
    when p_mmr < 800 then 'Croak'::rank_tier
    when p_mmr < 1600 then 'Hum'::rank_tier
    when p_mmr < 2400 then 'Chord'::rank_tier
    when p_mmr < 3200 then 'Melody'::rank_tier
    when p_mmr < 4000 then 'Crescendo'::rank_tier
    when p_mmr < 4800 then 'Forte'::rank_tier
    when p_mmr < 5600 then 'Virtuoso'::rank_tier
    when p_mmr < 6400 then 'Maestro'::rank_tier
    else 'Encore'::rank_tier
  end;
$$;

-- Helper: MMR to division (1-3, where 1 is highest)
create or replace function public.mmr_to_division(p_mmr int)
returns int language sql immutable as $$
  select case
    when p_mmr >= 6400 then 1 -- Encore has no divisions
    when p_mmr % 800 < 267 then 1
    when p_mmr % 800 < 534 then 2
    else 3
  end;
$$;

-- Rank decay cron (run weekly)
create or replace function public.apply_rank_decay()
returns void language plpgsql as $$
declare
  v_user record;
begin
  for v_user in
    select user_id, mmr, tier from public.ranks
    where tier in ('Forte','Virtuoso','Maestro','Encore')
      and last_match_at < now() - interval '7 days'
      and decay_warning_sent = false
  loop
    -- Send warning notification (implement via Supabase Realtime or push)
    update public.ranks set decay_warning_sent = true where user_id = v_user.user_id;
  end loop;

  -- Apply decay for users inactive > 14 days
  update public.ranks set
    mmr = greatest(mmr - 50, 1000),
    tier = public.mmr_to_tier(greatest(mmr - 50, 1000)),
    division = public.mmr_to_division(greatest(mmr - 50, 1000)),
    updated_at = now()
  where tier in ('Forte','Virtuoso','Maestro','Encore')
    and last_match_at < now() - interval '14 days';
end;
$$;

-- Season reset function (run at season end)
create or replace function public.process_season_end(p_old_season_id uuid, p_new_season_id uuid)
returns void language plpgsql as $$
begin
  -- Soft reset MMR: new_mmr = old_mmr * 0.88 + 1200
  update public.ranks set
    mmr = round(mmr * 0.88 + 1200),
    tier = public.mmr_to_tier(round(mmr * 0.88 + 1200)),
    division = public.mmr_to_division(round(mmr * 0.88 + 1200)),
    season_id = p_new_season_id,
    placement_remaining = 5,
    wins = 0,
    losses = 0,
    streak = 0,
    decay_warning_sent = false,
    updated_at = now()
  where season_id = p_old_season_id;

  -- Update glicko ratings accordingly
  update public.glicko_ratings set
    rating = public.mmr_to_glicko(round(public.glicko_to_mmr(rating) * 0.88 + 1200)),
    rd = greatest(rd, 200), -- Increase uncertainty
    last_updated = now()
  where user_id in (select user_id from public.ranks where season_id = p_new_season_id);

  -- Archive leaderboards
  insert into public.leaderboards_archive
  select *, now() as archived_at from public.leaderboards where season_id = p_old_season_id;

  -- Clear current leaderboards for new season
  delete from public.leaderboards where season_id = p_new_season_id;
end;
$$;

-- Create archive table for leaderboards
create table if not exists public.leaderboards_archive (
  like public.leaderboards including all,
  archived_at timestamptz default now()
);