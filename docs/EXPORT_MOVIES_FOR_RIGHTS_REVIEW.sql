-- KADER: export the real Supabase catalog for title-by-title rights review.
-- Run in Supabase SQL Editor, then use Download CSV on the results.
-- This exports metadata only. It does not prove ownership or grant streaming rights.
-- Do not export user data, credentials, private storage tokens, or customer information.

SELECT
  id AS catalog_id,
  title,
  category AS content_type,
  release_year,
  language AS version_language,
  country,
  is_published,
  watch_url,
  video_url,
  subtitle_label,
  subtitle_language,
  subtitles_url
FROM public.movies
ORDER BY category, title, id;
