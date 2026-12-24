# KADER playback hardening change — 2026-12-24

## Change committed
Original playback change: `e78143719c82a3ed4ba4e3d742dde40e45766b62`

Follow-up catalog data-minimization change: `589c28551ac62895abb17f78773419a92e07a52f`

In `index.html`, `getVideoUrl(movie)` now returns an empty value instead of accepting `movies.video_url` as a playback source. This prevents the player from falling back to arbitrary direct HTTPS video URLs. The playback path can still use:
- a file in the private `kader-videos` bucket, after the existing RPC authorization check and a five-minute signed URL; or
- an embeddable `watch_url` source, after the same authorization check.

The catalog queries have also been changed to omit the legacy `video_url` column, reducing accidental exposure to the browser. This does not delete or secure old values at the database/API layer.

## User impact
Legacy rows that only have `video_url` and no `video_storage_path` or supported `watch_url` will no longer play in the app until their media is migrated to private storage or a documented authorized embed source is configured. This is an intentional fail-closed security trade-off.

## Deployment / validation status at audit time
- GitHub Actions deployment workflow: queued.
- GitHub Actions validation workflow: queued.
- No successful build or deployment is claimed yet.
- Supabase migration `supabase/title-rights-release-gate.sql` remains unapplied.
- No live database, browser, or playback tests were performed.

## Why private storage
Supabase documentation explains that public bucket assets can be accessed by anyone with the URL, while private bucket downloads and signed URLs are governed by access policies; signed URLs remain usable until expiry. References:
- https://supabase.com/docs/guides/storage/security/access-control
- https://supabase.com/docs/guides/storage/serving/downloads

## Required next tests
1. Confirm the rights-gate migration and its prerequisites are installed in a test Supabase project.
2. Test signed URL creation for allowed and denied accounts.
3. Confirm old direct `video_url` values cannot be played through the KADER player.
4. Confirm approved private-storage media plays and signed URLs expire.
5. Confirm only title-specific documented rights and required Algerian clearance allow a title through the release gate.

This is a code change and technical status note, not a license or legal clearance.
