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
The new function currently accepts a NULL `license_start_date` or `license_end_date`. That means a record can pass the date check without a documented validity window. Before production use, require both dates and check that start <= today <= end. If a particular rights agreement genuinely has no fixed end date, record a separately reviewed exception with documentary evidence rather than silently treating NULL as unlimited.

### 3. Additional release evidence should be mandatory
The current gate checks a non-empty license reference, DZ territory, QA_PASSED, and a CNC clearance status/reference. It does not yet require:
- a populated rights holder;
- an identifiable evidence document or controlled evidence location;
- reviewer identity and review timestamp;
- an explicit match between the contract's platform and business-model grants and the actual KADER service.

Do not set QA_PASSED merely to make playback work. A human rights reviewer must verify the actual agreement and applicable Algerian requirements.

### 4. Existing public video URLs remain a separate exposure
The current playback code checks `kader_can_access_movie`, then uses a private-storage signed URL when `video_storage_path` exists. If no private path exists, it can still use `video_url` directly. The repository's platform notes already warn that old public URLs are not moved or protected automatically.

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
