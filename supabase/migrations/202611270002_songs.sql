-- Enhanced songs catalog
create table if not exists public.songs (
  id text primary key,
  title text not null check (length(title) between 1 and 120),
  artist text not null check (length(artist) between 1 and 120),
  genre text not null default 'Pop',
  language text not null default 'English',
  duration_seconds int not null default 0 check (duration_seconds between 0 and 7200),
  cover_color text not null default 'FF7657D5' check (cover_color ~ '^[0-9A-Fa-f]{8}$'),
  cover_url text,
  is_featured boolean not null default false,
  bpm int check (bpm between 40 and 220),
  difficulty text check (difficulty in ('easy','normal','hard','expert')),
  midi_ref_path text, -- Storage path to reference .mid
  created_at timestamptz default now()
);

alter table public.songs
  add column if not exists bpm int check (bpm between 40 and 220),
  add column if not exists difficulty text check (difficulty in ('easy','normal','hard','expert')),
  add column if not exists midi_ref_path text;

create index if not exists songs_title_idx on public.songs (title);
create index if not exists songs_genre_idx on public.songs (genre);
create index if not exists songs_language_idx on public.songs (language);
create index if not exists songs_difficulty_idx on public.songs (difficulty);
create index if not exists songs_featured_idx on public.songs (is_featured) where is_featured = true;

alter table public.songs enable row level security;

create policy "Public read songs"
  on public.songs for select using (true);

-- Storage bucket for MIDI references
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('midi-refs', 'midi-refs', true, 10485760, array['audio/midi','application/octet-stream'])
on conflict (id) do nothing;

create policy "MIDI refs are publicly accessible"
  on storage.objects for select using (bucket_id = 'midi-refs');

-- Sample data (matches the hardcoded songs in main.dart)
insert into public.songs (id, title, artist, genre, language, duration_seconds, cover_color, is_featured, bpm, difficulty)
values
  ('song-001', 'Bituin', 'Clara Sol', 'OPM', 'Filipino', 218, 'FF573F9E', true, 92, 'normal'),
  ('song-002', 'Paper Skies', 'June Harbor', 'Pop', 'English', 194, 'FF367D82', false, 120, 'easy'),
  ('song-003', 'Dahan-Dahan', 'Mila Reyes', 'OPM', 'Filipino', 231, 'FFAE654C', false, 88, 'normal'),
  ('song-004', 'Midnight Radio', 'The Satellites', 'R&B', 'English', 207, 'FF4F658D', false, 96, 'normal'),
  ('song-005', 'Golden Hourglass', 'Luna Vale', 'Indie', 'English', 202, 'FFB07945', false, 104, 'hard'),
  ('song-006', 'Tahanan', 'Amihan', 'OPM', 'Filipino', 245, 'FF39715F', false, 84, 'easy')
on conflict (id) do nothing;