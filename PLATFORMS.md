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
- Latest Android debug build: successful. GitHub Actions artifact `KADER-Android-debug` was produced from commit `6f0e53bd2e6ded872bc3b6a80edf94cc5c38b550` (run `47958761291`). It is a debug APK for testing, not a production-signed release.
- Android TV metadata is included: Leanback launcher category, optional touchscreen and TV banner.
- This is a testing APK, not a production-signed Play Store release. Physical phone/TV, D-pad, playback and account testing remain required.

## iOS

- Workflow: `.github/workflows/ios-simulator.yml`
- The iOS Simulator workflow is queued (run `47958761468`); no simulator artifact is available yet.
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
- The app reads the resulting subscription and shows its plan/expiry. Catalogue access restrictions by plan still need to be connected and tested; do not treat the subscription label alone as enforcement.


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
