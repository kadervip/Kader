-- KADER: optional subtitle metadata for the built-in video player.
-- Run once in Supabase SQL Editor. Subtitle files must be WebVTT (.vtt)
-- and hosted at an HTTPS URL that permits browser access (CORS).
alter table public.movies
  add column if not exists subtitles_url text,
  add column if not exists subtitle_language text default 'ar',
  add column if not exists subtitle_label text default 'العربية';

comment on column public.movies.subtitles_url is
  'HTTPS URL to a WebVTT subtitle file (.vtt); optional.';
comment on column public.movies.subtitle_language is
  'BCP-47 language tag for subtitles, e.g. ar, fr, en.';
comment on column public.movies.subtitle_label is
  'Human-readable subtitle track label, e.g. العربية or Français.';
