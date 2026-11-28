create table if not exists public.songs (
  id text primary key,
  title text not null check (length(title) between 1 and 120),
  artist text not null check (length(artist) between 1 and 120),
  genre text not null default 'Pop',
  language text not null default 'English',
  duration_seconds integer not null default 0
    check (duration_seconds >= 0 and duration_seconds <= 7200),
  cover_color text not null default 'FF7657D5'
    check (cover_color ~ '^[0-9A-Fa-f]{8}$'),
  cover_url text,
  is_featured boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists songs_title_idx on public.songs (title);

alter table public.songs enable row level security;

drop policy if exists "Anyone can read the song catalog" on public.songs;
create policy "Anyone can read the song catalog"
  on public.songs for select
  to anon, authenticated
  using (true);

insert into public.songs (
  id, title, artist, genre, language, duration_seconds, cover_color, is_featured
) values
  ('song-001', 'Bituin', 'Clara Sol', 'OPM', 'Filipino', 218, 'FF573F9E', true),
  ('song-002', 'Paper Skies', 'June Harbor', 'Pop', 'English', 194, 'FF367D82', false),
  ('song-003', 'Dahan-Dahan', 'Mila Reyes', 'OPM', 'Filipino', 231, 'FFAE654C', false),
  ('song-004', 'Midnight Radio', 'The Satellites', 'R&B', 'English', 207, 'FF4F658D', false),
  ('song-005', 'Golden Hourglass', 'Luna Vale', 'Indie', 'English', 202, 'FFB07945', false),
  ('song-006', 'Tahanan', 'Amihan', 'OPM', 'Filipino', 245, 'FF39715F', false)
on conflict (id) do nothing;
