-- KADER private video storage.
-- Run this migration in Supabase SQL Editor before uploading any video files.
-- Store object paths in movies.video_storage_path, e.g. "123/feature-film.mp4".
-- Keep the bucket private. Do not put licensed video files in a public bucket.

alter table public.movies
  add column if not exists video_storage_path text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'kader-videos',
  'kader-videos',
  false,
  2147483648,
  array['video/mp4','video/webm','video/ogg','application/vnd.apple.mpegurl','application/x-mpegURL']
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "KADER entitled users read private videos" on storage.objects;
create policy "KADER entitled users read private videos"
on storage.objects for select
to anon, authenticated
using (
  bucket_id = 'kader-videos'
  and case
    when split_part(name, '/', 1) ~ '^[0-9]+
);

drop policy if exists "KADER admins upload private videos" on storage.objects;
create policy "KADER admins upload private videos"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);

drop policy if exists "KADER admins update private videos" on storage.objects;
create policy "KADER admins update private videos"
on storage.objects for update
to authenticated
using (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
)
with check (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);

drop policy if exists "KADER admins delete private videos" on storage.objects;
create policy "KADER admins delete private videos"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);

    then public.kader_can_access_movie(split_part(name, '/', 1)::bigint)
    else false
  end
);

drop policy if exists "KADER admins upload private videos" on storage.objects;
create policy "KADER admins upload private videos"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);

drop policy if exists "KADER admins update private videos" on storage.objects;
create policy "KADER admins update private videos"
on storage.objects for update
to authenticated
using (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
)
with check (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);

drop policy if exists "KADER admins delete private videos" on storage.objects;
create policy "KADER admins delete private videos"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'kader-videos'
  and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  )
);
