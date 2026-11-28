create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_username text;
  v_season_id uuid;
begin
  v_username := lower(regexp_replace(
    coalesce(new.raw_user_meta_data ->> 'username', ''),
    '[^a-z0-9_]',
    '',
    'g'
  ));
  v_username := left(v_username, 20);
  if length(v_username) < 3 then
    v_username := 'singer_' || substr(replace(new.id::text, '-', ''), 1, 8);
  elsif exists (
    select 1 from public.profiles where username = v_username
  ) then
    v_username := left(v_username, 11) || '_' ||
      substr(replace(new.id::text, '-', ''), 1, 8);
  end if;

  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    v_username,
    nullif(new.raw_user_meta_data ->> 'display_name', '')
  )
  on conflict (id) do nothing;

  select id into v_season_id
  from public.seasons
  where is_active = true
  order by number desc
  limit 1;

  insert into public.ranks (user_id, season_id)
  values (new.id, v_season_id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

insert into public.ranks (user_id, season_id)
select
  p.id,
  (
    select id
    from public.seasons
    where is_active = true
    order by number desc
    limit 1
  )
from public.profiles p
on conflict (user_id) do nothing;

create or replace function public.get_or_create_user_rank()
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_rank public.ranks%rowtype;
  v_season_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select id into v_season_id
  from public.seasons
  where is_active = true
  order by number desc
  limit 1;

  insert into public.ranks (user_id, season_id)
  values (v_user_id, v_season_id)
  on conflict (user_id) do nothing;

  select * into v_rank
  from public.ranks
  where user_id = v_user_id;

  return to_jsonb(v_rank);
end;
$$;

revoke all on function public.get_or_create_user_rank() from public, anon;
grant execute on function public.get_or_create_user_rank() to authenticated;
