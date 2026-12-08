# loveCo-op (Duo)

Duo is a long-distance couples app for Android and iOS (plus a Flutter Web
admin dashboard, added in a later section). This repository is the mobile app.

Display name: **loveCo-op**. Dart package name: `duo`. Bundle and package ID:
`com.lovecoop.duo` (dev flavor: `com.lovecoop.duo.dev`).

## Status

**Section 0 (foundation).** Themed splash, theme (light and dark), localization
scaffold (5 languages), router, shared widgets, flavors, CI stub.

## Requirements

| Tool | Version | Notes |
| --- | --- | --- |
| Flutter | 3.50.1 (stable) | Dart 3.14.0 ships with it. https://docs.flutter.dev/get-started/install |
| Git | any recent | Required by Flutter |
| Android Studio | current | Provides the Android SDK and emulator |
| Xcode | current | **macOS only.** Needed for iOS builds (see "iOS" below) |

## Setup (Windows)

```powershell
cd duo
flutter pub get
Copy-Item .env.example .env.json
flutter analyze
flutter test
```

`flutter pub get` also generates the localization code in
`lib/core/localization/generated/`. Commit that folder when it changes.

## Running

```powershell
# Development flavor (adds the DEV badge, separate app ID)
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=.env.json

# Production flavor
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=.env.json
```

Plain `flutter run` (no flags) starts the dev flavor through `lib/main.dart`.

## Configuration and secrets

- **Non-secret config** lives in `.env.json`, created by copying `.env.example`.
  It is read with `--dart-define-from-file`. The file is git-ignored.
- **Never commit** `.env`, `.env.json`, `lib/core/config/secrets.dart`,
  `google-services.json`, `GoogleService-Info.plist`, keystores (`*.jks`,
  `*.keystore`), or `key.properties`.
- **Server secrets** (Gemini key, RevenueCat keys) live in Firebase Secret
  Manager and are used only by Cloud Functions. They never ship in the app.

## Firebase (added in Section 1)

Firebase is deferred until the Firebase project is created. When you do it:

1. Create one project (`duo` or `loveCo-op`) in the Firebase console, region
   `us-central1`, on the Blaze plan.
2. Add an Android app with package `com.lovecoop.duo.dev` (dev) and
   `com.lovecoop.duo` (prod). Download `google-services.json` into
   `android/app/` (dev and prod can share one file with both app IDs).
3. Add an iOS app with bundle `com.lovecoop.duo`. Download
   `GoogleService-Info.plist` into `ios/Runner/` (requires a Mac or cloud Mac).

## iOS

iOS builds and signing require macOS with Xcode, or a cloud Mac (for example
Codemagic). The Windows machine cannot build or sign iOS. iOS flavors (Xcode
schemes) are set up on the Mac in a later section.

## Open decisions

These are tracked so they are not forgotten:

- **Material library.** Flutter 3.50 deprecates `package:flutter/material.dart`
  in favor of `package:material_ui`. The analyzer's deprecation notices are
  suppressed in `analysis_options.yaml` (`deprecated_member_use`,
  `migrate_design_widgets`) until this is decided. Adding `material_ui` is not
  yet approved.
- **Sign in with Apple.** Required by App Store guideline 4.8 when Google
  sign-in is offered on iOS. To be added in Section 1.
- **Android minSdk.** The spec asks for 23. `flutter build` rewrites
  `minSdk` to `flutter.minSdkVersion` on every build, so this project uses
  Flutter's default. Decided in Section 0; revisit if the spec needs 23.
- **Riverpod version.** The spec asks for Riverpod 2, but Riverpod 2's code
  generator cannot be used with `mockito` 5.8 (conflicting `source_gen`
  versions). This project uses Riverpod 3 (`flutter_riverpod` 3.x,
  `riverpod_annotation` 4.x, `riverpod_generator` 4.x).

## Project layout

```
lib/
  main.dart, main_dev.dart, main_prod.dart   entry points (flavors)
  bootstrap.dart                             provider overrides and runApp
  app.dart                                   root MaterialApp.router
  core/
    config/        flavor, env (dart-define), Remote Config defaults
    theme/         colors, typography, light/dark ThemeData, motion
    localization/  ARB files (arb/), generated/ output, locale controller
    router/        go_router setup
    widgets/       shared UI (buttons, cards, press scale, backgrounds)
  features/
    splash/        launch screen
assets/
  fonts/           Inter and Fraunces (SIL OFL 1.1, see OFL-*.txt)
  lottie/          placeholder animations
test/
  helpers/         test app builder
  core/            unit tests for locale and theme mode
```

## Quality checks

```powershell
flutter analyze   # must report "No issues found"
flutter test
```

The CI workflow in `.github/workflows/flutter-ci.yml` runs both on every pull
request.

## Learn more

- [Flutter documentation](https://docs.flutter.dev/)
- [Riverpod](https://riverpod.dev/)
- [go_router](https://pub.dev/packages/go_router)
