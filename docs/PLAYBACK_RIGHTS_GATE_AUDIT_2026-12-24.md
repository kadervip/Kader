# KADER — playback and rights-control code audit
Audit date: 2026-12-24
Repository reviewed: kadervip/Kader, default branch main
Scope: static inspection of index.html only. No live Supabase access, no runtime test, no deployment test.

## Findings

### 1. Subscription entitlement is checked before playback
The current `openWatch(movie)` function calls the Supabase RPC `kader_can_access_movie` and stops when the RPC errors or returns anything other than true. This is useful for subscription entitlement, but it does not by itself establish copyright permission.

### 2. No title-level rights status is checked in the inspected playback path
The movie-loading query selects catalog and playback fields such as `video_url`, `watch_url`, `video_storage_path`, and `is_published`. The inspected `openWatch` path checks subscription access, then chooses a direct URL or private-storage path. It does not visibly require a title-level rights state such as `APPROVED` or `QA_PASSED`, a contract reference, territory, or license window.

### 3. A valid HTTPS URL is not proof of streaming rights
The helper `validHttpsUrl` validates URL syntax/protocol only. `getOfficialUrl` also contains public sample-video mappings for Big Buck Bunny and Elephants Dream. These are not a general licensing mechanism; each source and intended use still needs appropriate rights verification.

### 4. Publishing and subscription checks are separate from rights clearance
A catalog row being published, free, or accessible to a subscriber must not be interpreted as proof that KADER has the right to distribute it.

## Required release gate (design recommendation; not implemented)
Before enabling a title for playback, enforce all of the following server-side:
1. Title rights state is `QA_PASSED`.
2. A signed license evidence reference exists and has been reviewed by an authorized adult representative.
3. The license explicitly covers Algeria, KADER's platform/device types, and the business model.
4. Current date falls within the license term.
5. Any required Algerian CNC declaration/clearance and title-specific exploitation visa status has been verified by qualified counsel and recorded.
6. The subscription entitlement RPC still returns true.
7. The authorized media source is delivered by the licensor/approved delivery partner and passes technical QA.

Fail closed: if a rights field, evidence reference, territory, term, or required clearance is missing or cannot be verified, deny playback. Do not rely on client-side checks alone; enforce the decision in a trusted server-side function/RPC or protected delivery layer.

## Proposed database fields (review before migration)
- `rights_status` — enum/text constrained to UNVERIFIED, CONTACTED, IN_NEGOTIATION, APPROVED, QA_PASSED, EXPIRED, SUSPENDED, REJECTED.
- `rights_holder`
- `license_reference` (opaque internal reference; store actual contract in restricted document storage)
- `license_territories`
- `license_platforms`
- `license_business_models`
- `license_start_date`, `license_end_date`
- `cnc_declaration_reference`
- `film_visa_status`, `film_visa_reference`
- `rights_reviewed_at`, `rights_reviewed_by`

Do not store signed contracts in public catalog rows or expose private contract URLs to client users. Limit write permissions to authorized administrators and audit all changes.

## Current conclusion
This is a static code review, not a live test. It identifies a design gap between subscription entitlement and title-level rights clearance. No code or database migration was changed by this audit. Do not treat KADER as cleared for commercial streaming until the legal and technical gates above are implemented and independently verified.
