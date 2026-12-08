# KADER platform delivery status

KADER's shared web application is built from the repository root and deployed automatically to GitHub Pages. The Capacitor scaffold packages the same web bundle for Android and iOS testing.

## Web app

- Live site: https://kadervip.github.io/Kader/
- Workflow: `.github/workflows/deploy-pages.yml`
- Every push to `main` builds `dist/` and deploys it to the `gh-pages` branch.
- Latest deployment check: successful; the deployed `gh-pages/index.html` was fetched and verified.

## Build the shared web bundle

```sh
npm install
npm run build
```

## Android

- Workflow: `.github/workflows/android-debug.yml`
- Produces an artifact named `KADER-Android-debug` containing a debug APK.
- Latest Android debug build: successful from commit `cf252d778b5af7c5149e65fc069760f897e0a0e3` (run `47959812086`, artifact `16123046535`). The APK was downloaded and verified; SHA-256: `651c2ea9548a6462db543fa8fa00150a0d52e370f316a9636170b910405b0e7e`. It is a debug APK for testing, not a production-signed release.
- Android TV metadata is included: Leanback launcher category, optional touchscreen and TV banner.
- This is a testing APK, not a production-signed Play Store release. Physical phone/TV, D-pad, playback and account testing remain required.

## iOS

- Workflow: `.github/workflows/ios-simulator.yml`
- Latest iOS Simulator workflow for commit `cf252d778b5af7c5149e65fc069760f897e0a0e3` failed (run `47959812005`). No installable iOS artifact is available.
- A simulator `.app` is not an IPA and cannot be installed directly on a physical iPhone.
- Physical iPhone distribution requires macOS/Xcode signing and Apple Developer provisioning. A signed archive and device testing are still outstanding.

## Television platforms

- Android TV / Google TV: an Android debug build with Leanback metadata exists; test remote focus, navigation and playback on physical devices before release.
- Samsung Tizen: requires a Tizen TV project, Samsung TV SDK packaging, remote-control integration and device testing.
- LG webOS: requires a webOS TV project, webOS SDK packaging, Magic Remote integration and device testing.
- Apple TV: requires a native tvOS target and tvOS-specific navigation/player integration. The iOS Simulator app is not an Apple TV app.
- Other smart TVs: browser support depends on the TV's browser, codecs and media APIs.

## Activation codes

- The app now has an account activation-code field and an admin-only code creation form.
- Backend migration: run `supabase/activation-codes.sql` in Supabase SQL Editor after `supabase/kader-roles-setup.sql`.
- Codes are single-use and support PREMIUM or VIP plans with a configurable duration (default 30 days). Renewals now extend an active subscription only when the new code matches the current plan; switching plans starts a fresh term.
- The app reads the resulting subscription and shows its plan/expiry. The repository includes `supabase/movie-access-control.sql` and UI support for marking individual titles free; this enforcement is not live until the migration is applied in Supabase and tested.


## Supabase migration prerequisites

Apply and verify database migrations in the target Supabase project; repository commits do not run SQL automatically.

1. Run `supabase/kader-roles-setup.sql` only after confirming the existing `user_roles` table and policies; retain exactly one intended admin.
2. Run `supabase/activation-codes.sql` after the role helper exists. Its renewal logic extends a currently active subscription only when the redeemed code matches the existing plan; a plan change starts a new term.
3. Run `supabase/movie-access-control.sql` to add the `movies.is_free` flag and define `kader_can_access_movie(bigint)`. This function allows admins all titles, permits anonymous/FREE users to watch only published titles marked `is_free`, and permits active PREMIUM/VIP subscriptions to watch all published titles.
4. Run `supabase/add-subtitles-support.sql` if subtitle tracks are needed.
5. Run `supabase/private-video-storage.sql` after the access-control migration so the private storage policy can call the entitlement function.

The web app now falls back to the original movie columns if optional subtitle/private-video columns are absent, so an unapplied optional migration should not prevent the catalogue itself from loading. Features that depend on those columns remain unavailable until the corresponding migration is applied.

The FREE catalogue is curated by admins using `movies.is_free`; the migration does not automatically calculate 0.5%. To target 0.5%, admins must mark only the chosen sample (roughly 0.5% of the published catalogue) as free, then verify access using FREE, PREMIUM, VIP, expired and anonymous accounts.

## Private video storage

- Migration: `supabase/private-video-storage.sql`.
- It creates a private `kader-videos` bucket, adds `movies.video_storage_path`, and applies storage object policies.
- The admin edit form supports uploading a video file to the private bucket; playback requests a five-minute signed URL after checking the movie entitlement.
- The migration must still be run in the target Supabase project. Existing public `video_url` links are not automatically moved or protected; each file must be uploaded and its storage path saved.
- A signed URL can be used until it expires, so this is access control rather than DRM or screen-recording prevention. Test uploads, playback, expiry and cross-account denial before release.

## Release and content requirements

1. Test sign-in, session persistence, browsing, profile/settings and admin access on each target platform.
2. Verify playback only with media KADER is authorized to distribute or embed. Device codec and DRM support vary; a title record or poster does not mean the video is playable.
3. Check posters against the exact title and language/version; do not use guessed or unrelated artwork.
4. Add platform privacy disclosures, content ratings, store artwork, support details and signed release builds.
5. Run physical-device and remote-control tests before claiming platform compatibility.

No signed iPhone IPA, Tizen package, webOS package or tvOS binary is currently produced.
