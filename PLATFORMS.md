# KADER platform delivery plan

KADER's current web application remains the shared product and Supabase backend. This repository now includes a Capacitor build scaffold for Android and iOS packaging.

## Build the shared web bundle

```sh
npm install
npm run build
```

## Automated Android debug build

The repository includes a GitHub Actions workflow at `.github/workflows/android-debug.yml`. It is configured to run on relevant pushes to `main` or manually from the repository's **Actions** tab using **Android debug APK** → **Run workflow**. A successful run uploads an artifact named `KADER-Android-debug` containing a debug APK. The artifact is temporary (14-day retention) and is for testing only; it is not a signed Play Store release.

## Generate native phone projects

```sh
npx cap add android
npx cap add ios
npm run cap:sync
```

Open the generated projects with Android Studio or Xcode. Android APK/AAB signing, store listing, privacy disclosures and device testing are separate release steps. iOS distribution requires Xcode on macOS and Apple Developer account access.

## Television support

- Android TV / Google TV: the automated Android build now adds a Leanback launcher category, marks touchscreen hardware optional and supplies a KADER TV banner. The APK still needs physical D-pad/focus and playback testing; a signed store release and final TV artwork are separate steps. The web TV mode remains an initial remote-navigation layer.
- Samsung Tizen: package and test a Tizen web application using Samsung's TV SDK and its remote-control APIs; publish through Samsung's developer process.
- LG webOS: package and test a webOS TV application using the webOS TV SDK and Magic Remote/keyboard events; publish through LG's developer process.
- Apple TV: requires a native tvOS target and tvOS-specific navigation/player integration; the iOS PWA is not an Apple TV app.
- Other smart TVs: use the browser version only where the television browser supports the required modern web APIs and video formats.

## Release requirements

1. Test sign-in, session persistence, content browsing and account security on each platform.
2. Verify playback only with media that KADER is authorized to distribute or embed. Browser/device codec support and DRM requirements vary.
3. Add platform-specific privacy disclosures, age/content ratings, store assets and support information.
4. Test on physical devices and remote controls before claiming compatibility.

No APK, IPA, Tizen package, webOS package or tvOS binary is produced by this repository scaffold alone.
