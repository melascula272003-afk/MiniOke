-- Bucket configuration only. Access policies are managed by the migrations.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('avatars', 'avatars', true, 5242880, array['image/png', 'image/jpeg', 'image/webp']),
  ('match-replays', 'match-replays', false, 10485760, array['application/json', 'application/gzip']),
  ('midi-refs', 'midi-refs', true, 10485760, array['audio/midi', 'application/octet-stream'])
on conflict (id) do update set
  name = excluded.name,
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;
