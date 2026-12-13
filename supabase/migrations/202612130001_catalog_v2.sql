-- MiniOke Phase 2: catalog v2 + user sync tables (NON-DESTRUCTIVE)
-- Adds license-aware catalog tables and versioned manifest support.
-- Existing songs/favorites/rooms data is preserved: columns are added,
-- nothing is dropped, and every existing song is marked 'unverified'.

-- ---------------------------------------------------------------------------
-- 1. Catalog entities
-- ---------------------------------------------------------------------------
create table if not exists public.artists (
  id text primary key,
  name text not null check (length(name) between 1 and 160),
  sort_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.genres (
  id text primary key,
  name text not null check (length(name) between 1 and 60),
  slug text not null unique
);

alter table public.songs
  add column if not exists artist_id text references public.artists(id),
  add column if not exists album text,
  add column if not exists musical_key text,
  add column if not exists license_status text not null default 'unverified'
    check (license_status in ('unverified','verified','rejected')),
  add column if not exists source text,
  add column if not exists source_track_id text,
  add column if not exists catalog_version bigint not null default 0,
  add column if not exists updated_at timestamptz not null default now();

-- Backfill artists from the existing text column (keeps songs.artist intact).
insert into public.artists (id, name)
select
  'artist-' || substr(md5(lower(trim(artist))), 1, 16),
  min(artist)
from public.songs
where artist is not null and trim(artist) <> ''
group by lower(trim(artist))
on conflict (id) do nothing;

update public.songs s
set artist_id = a.id
from public.artists a
where s.artist_id is null and lower(trim(s.artist)) = lower(a.name);

-- Backfill genres from the existing text column (keeps songs.genre intact).
insert into public.genres (id, name, slug)
select distinct
  'genre-' || substr(md5(lower(trim(genre))), 1, 16),
  min(genre),
  lower(regexp_replace(trim(genre), '[^a-zA-Z0-9]+', '-', 'g'))
from public.songs
where genre is not null and trim(genre) <> ''
group by lower(trim(genre))
on conflict do nothing;

create table if not exists public.song_genres (
  song_id text not null references public.songs(id) on delete cascade,
  genre_id text not null references public.genres(id) on delete cascade,
  primary key (song_id, genre_id)
);

insert into public.song_genres (song_id, genre_id)
select s.id, g.id
from public.songs s
join public.genres g on g.slug = lower(regexp_replace(trim(s.genre), '[^a-zA-Z0-9]+', '-', 'g'))
on conflict do nothing;

create table if not exists public.lyrics (
  id text primary key,
  song_id text not null references public.songs(id) on delete cascade,
  format text not null default 'lrc',
  language text,
  content text not null,
  offset_ms int not null default 0,
  license_id text,
  attribution text,
  has_word_timing boolean not null default false,
  catalog_version bigint not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.audio_assets (
  id text primary key,
  song_id text not null references public.songs(id) on delete cascade,
  kind text not null check (kind in ('instrumental','guide_vocal','preview','full')),
  storage_path text not null,
  url text,
  mime_type text not null default 'audio/mp4',
  bitrate int,
  checksum_sha256 text not null,
  size_bytes bigint not null default 0,
  duration_ms int not null default 0,
  sample_rate int,
  channels int,
  is_downloadable boolean not null default true,
  catalog_version bigint not null default 0,
  updated_at timestamptz not null default now(),
  unique (song_id, kind)
);

create table if not exists public.licenses (
  id text primary key,
  song_id text not null references public.songs(id) on delete cascade,
  license_type text not null,
  license_source text not null,
  rights_holder text not null,
  proof_url text,
  license_id_external text,
  attribution_text text,
  allows_commercial boolean not null default false,
  allows_derivatives boolean not null default false,
  verified_at timestamptz,
  status text not null default 'unverified'
    check (status in ('unverified','verified','rejected')),
  catalog_version bigint not null default 0,
  updated_at timestamptz not null default now()
);

create index if not exists songs_artist_id_idx on public.songs (artist_id);
create index if not exists songs_license_status_idx on public.songs (license_status);
create index if not exists lyrics_song_idx on public.lyrics (song_id);
create index if not exists audio_assets_song_idx on public.audio_assets (song_id);
create index if not exists licenses_song_idx on public.licenses (song_id);

-- Every existing song gets an explicit unverified license row (nothing deleted).
insert into public.licenses (id, song_id, license_type, license_source, rights_holder, status)
select 'legacy-' || s.id, s.id, 'unknown', 'legacy-import', 'unknown', 'unverified'
from public.songs s
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- 2. User sync tables
-- ---------------------------------------------------------------------------
create table if not exists public.user_favorites (
  user_id uuid not null references public.profiles(id) on delete cascade,
  song_id text not null references public.songs(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, song_id)
);

create table if not exists public.user_playlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  client_id text,
  name text not null check (length(name) between 1 and 120),
  cover_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, client_id)
);

create table if not exists public.user_playlist_items (
  playlist_id uuid not null references public.user_playlists(id) on delete cascade,
  song_id text not null references public.songs(id) on delete cascade,
  position int not null,
  added_at timestamptz not null default now(),
  primary key (playlist_id, song_id)
);

-- ---------------------------------------------------------------------------
-- 3. Versioned catalog manifest
-- ---------------------------------------------------------------------------
create table if not exists public.catalog_state (
  id boolean primary key default true check (id),
  current_version bigint not null default 0
);
insert into public.catalog_state (id, current_version) values (true, 0)
on conflict (id) do nothing;

create table if not exists public.catalog_tombstones (
  entity text not null,
  entity_id text not null,
  catalog_version bigint not null,
  deleted_at timestamptz not null default now(),
  primary key (entity, entity_id, catalog_version)
);

create or replace function public.next_catalog_version()
returns bigint
language sql
security definer
set search_path = public, pg_temp
as $$
  update public.catalog_state
  set current_version = current_version + 1
  where id
  returning current_version;
$$;

revoke all on function public.next_catalog_version() from public, anon, authenticated;

create or replace function public.assign_catalog_version()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.catalog_version := public.next_catalog_version();
  new.updated_at := now();
  return new;
end;
$$;

create or replace function public.record_catalog_tombstone()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  insert into public.catalog_tombstones (entity, entity_id, catalog_version)
  values (tg_argv[0], old.id, public.next_catalog_version());
  return old;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array['songs','lyrics','audio_assets','licenses'] loop
    execute format('drop trigger if exists %I_catalog_version on public.%I', t, t);
    execute format(
      'create trigger %I_catalog_version before insert or update on public.%I
       for each row execute function public.assign_catalog_version()', t, t);
    execute format('drop trigger if exists %I_catalog_tombstone on public.%I', t, t);
    execute format(
      'create trigger %I_catalog_tombstone after delete on public.%I
       for each row execute function public.record_catalog_tombstone(%L)', t, t, t);
  end loop;
end $$;

-- Bumps the version for pre-existing rows so a fresh client can sync them.
update public.songs set catalog_version = public.next_catalog_version()
where catalog_version = 0;

create or replace function public.get_catalog_manifest(p_since bigint default 0)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  with v as (
    select current_version from public.catalog_state where id
  )
  select jsonb_build_object(
    'version', (select current_version from v),
    'since', p_since,
    'artists', coalesce((
      select jsonb_agg(to_jsonb(a)) from public.artists a
    ), '[]'::jsonb),
    'genres', coalesce((
      select jsonb_agg(to_jsonb(g)) from public.genres g
    ), '[]'::jsonb),
    'songs', coalesce((
      select jsonb_agg(to_jsonb(s)) from public.songs s
      where s.catalog_version > p_since
    ), '[]'::jsonb),
    'song_genres', coalesce((
      select jsonb_agg(to_jsonb(sg)) from public.song_genres sg
    ), '[]'::jsonb),
    'lyrics', coalesce((
      select jsonb_agg(to_jsonb(l)) from public.lyrics l
      where l.catalog_version > p_since
    ), '[]'::jsonb),
    'audio_assets', coalesce((
      select jsonb_agg(to_jsonb(a)) from public.audio_assets a
      where a.catalog_version > p_since
    ), '[]'::jsonb),
    'licenses', coalesce((
      select jsonb_agg(to_jsonb(l)) from public.licenses l
      where l.catalog_version > p_since
    ), '[]'::jsonb),
    'tombstones', coalesce((
      select jsonb_agg(to_jsonb(t)) from public.catalog_tombstones t
      where t.catalog_version > p_since
    ), '[]'::jsonb)
  );
$$;

revoke all on function public.get_catalog_manifest(bigint) from public, anon;
grant execute on function public.get_catalog_manifest(bigint) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- 4. RLS
-- ---------------------------------------------------------------------------
alter table public.artists enable row level security;
alter table public.genres enable row level security;
alter table public.song_genres enable row level security;
alter table public.lyrics enable row level security;
alter table public.audio_assets enable row level security;
alter table public.licenses enable row level security;
alter table public.catalog_state enable row level security;
alter table public.catalog_tombstones enable row level security;
alter table public.user_favorites enable row level security;
alter table public.user_playlists enable row level security;
alter table public.user_playlist_items enable row level security;

drop policy if exists "Public read artists" on public.artists;
create policy "Public read artists" on public.artists for select using (true);
drop policy if exists "Public read genres" on public.genres;
create policy "Public read genres" on public.genres for select using (true);
drop policy if exists "Public read song genres" on public.song_genres;
create policy "Public read song genres" on public.song_genres for select using (true);
drop policy if exists "Public read lyrics" on public.lyrics;
create policy "Public read lyrics" on public.lyrics for select using (true);
drop policy if exists "Public read audio assets" on public.audio_assets;
create policy "Public read audio assets" on public.audio_assets for select using (true);
drop policy if exists "Public read licenses" on public.licenses;
create policy "Public read licenses" on public.licenses for select using (true);

drop policy if exists "Users manage own favorites" on public.user_favorites;
create policy "Users manage own favorites" on public.user_favorites for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users manage own playlists" on public.user_playlists;
create policy "Users manage own playlists" on public.user_playlists for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users manage own playlist items" on public.user_playlist_items;
create policy "Users manage own playlist items" on public.user_playlist_items for all
  using (exists (
    select 1 from public.user_playlists p
    where p.id = playlist_id and p.user_id = auth.uid()
  ))
  with check (exists (
    select 1 from public.user_playlists p
    where p.id = playlist_id and p.user_id = auth.uid()
  ));

-- Private bucket for licensed/karaoke audio; delivery uses signed URLs.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'song-audio', 'song-audio', false, 52428800,
  array['audio/mp4','audio/aac','audio/mpeg','audio/ogg','audio/wav']
)
on conflict (id) do nothing;
