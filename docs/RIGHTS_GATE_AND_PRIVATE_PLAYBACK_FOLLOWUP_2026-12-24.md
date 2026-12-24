# KADER — Playback and rights-gate follow-up audit
Date: 2026-12-24
Repository reviewed: `kadervip/Kader`
Scope: static review of the committed rights-gate SQL, existing storage policies, and playback code. No live Supabase database was accessed and no runtime/browser test was performed.

## Findings

### 1. The rights-gate migration has prerequisites
`supabase/title-rights-release-gate.sql` replaces `public.kader_can_access_movie(bigint)` and references:
- `movies.is_free`
- `kader_subscriptions.plan`, `starts_at`, and `expires_at`
- `user_roles.user_id` and `role`

The existing repository creates `movies.is_free` in `supabase/movie-access-control.sql` and the subscription table in `supabase/activation-codes.sql`. Apply and verify those prerequisites first, or the new function may fail to install. Review the complete migration order against the live schema before execution.

### 2. License date fields currently allow an indefinite term
The migration has now been hardened in the repository to require both license dates, a currently valid date range, and start <= end. NULL dates fail closed. The live Supabase function is not updated until an authorized operator applies and tests the migration.

### 3. Additional release evidence should be mandatory
The repository migration now also requires a populated rights holder, non-empty platform and business-model grant arrays, reviewer identity, review timestamp, and non-empty CNC clearance reference. It still relies on a human reviewer to verify the actual contract/evidence and to populate those fields correctly; the migration has not been applied to live Supabase.

Do not set QA_PASSED merely to make playback work. A human rights reviewer must verify the actual agreement and applicable Algerian requirements.

### 4. Existing public video URLs remain a separate exposure
The current playback code checks `kader_can_access_movie`, then uses a private-storage signed URL when `video_storage_path` exists. The client catalog queries have now also stopped selecting the legacy `video_url` field, and the playback helper returns no direct legacy URL. This does not remove old URLs from the database or protect a URL already exposed elsewhere.

A database playback gate cannot make a third-party/public video URL private. For any title whose media is controlled by KADER, use the private `kader-videos` bucket and a short-lived signed URL after authorization. Remove or disable direct public-file fallback for controlled media. External watch links should only be used when the rights agreement explicitly permits that distribution method and the destination is an authorized provider.

Supabase documents that public bucket assets are accessible to anyone with the URL, while private-bucket downloads and signed URL creation are subject to Storage access policies; a signed URL then remains usable until expiry. See:
- https://supabase.com/docs/guides/storage/security/access-control
- https://supabase.com/docs/guides/storage/buckets/fundamentals
- https://supabase.com/docs/guides/storage/serving/downloads

### 5. Storage policy alignment
The private bucket's SELECT policy calls `kader_can_access_movie` using the movie ID encoded as the first path segment. Keep the path format `<movie_id>/<filename>`; test that malformed paths are denied, and test anonymous, FREE, PREMIUM, VIP, admin, expired-subscription, expired-license, and unapproved-title cases after the migration is installed.

## Safe implementation sequence

1. Back up the live database schema and export the movies metadata.
2. Confirm the actual schema matches the repository prerequisites.
3. Review and harden the rights-gate migration, especially mandatory license dates and evidence fields.
4. Apply the migration only in a test project first.
5. Verify the Storage bucket is private and the SELECT policy calls the hardened gate.
6. Remove public direct-file fallback for controlled KADER media.
7. Test authorization for each account/rights state before production rollout.
8. Keep every title UNVERIFIED until a valid title-specific grant and applicable Algerian clearance are reviewed.

## Status
- GitHub repository review: completed.
- Supabase production changes: not applied.
- Live database checks: not performed.
- Title licenses: none verified by this audit.
- Runtime playback tests: not performed.

This document is a technical review, not legal advice or proof that any title is licensed.
