# fastlane — Ninho

Build lanes for Android and iOS. CI runs the Android `flutter build` commands
directly (see `.github/workflows/ci.yml`); these lanes are for local builds
and for future release automation.

## Setup

```sh
bundle install
```

## Lanes

| Lane | Command | Output |
| --- | --- | --- |
| Android APK | `bundle exec fastlane android build_apk` | `build/app/outputs/flutter-apk/app-release.apk` |
| Android App Bundle | `bundle exec fastlane android build_aab` | `build/app/outputs/bundle/release/app-release.aab` |
| Android (both) | `bundle exec fastlane android build` | both of the above |
| iOS (no codesign) | `bundle exec fastlane ios build` | `build/ios/iphoneos/Runner.app` |

The iOS lane builds with `--no-codesign`: it validates that the app
compiles without an Apple Developer account or signing identity. The
Android release build currently signs with the debug key (see
`android/app/build.gradle.kts`); release signing is issue #58.

## Signing and deployment (future)

Release signing, `supply` (Play Store) and `pilot` (App Store) are **not**
configured yet — that is issue #58. When they land, credentials come from
GitHub Secrets / fastlane match. Never commit a keystore, certificate,
`key.properties`, `.p12`, `.mobileprovision` or any secret to this repo.
