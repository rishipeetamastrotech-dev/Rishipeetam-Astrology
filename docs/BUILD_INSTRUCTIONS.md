# Build

Flutter 3.50.3 at `C:\src\flutter`. In `apps/mobile`:

    flutter pub get
    flutter analyze
    flutter test
    flutter build apk --debug
    flutter build apk --release

Output: `apps/mobile/build/app/outputs/flutter-apk/`.
Package id: `com.rishipeetam.bhairava_sadhana` (cannot change after the first Play Store upload).
Version: `version:` in `pubspec.yaml` (name+code).

## Release signing (not set up)
The release APK is currently signed with the debug key: for phone testing only, not for the Play Store.
Create a keystore with `keytool`, reference it from `android/key.properties` (never commit either),
and add a `signingConfigs.release` block in `android/app/build.gradle.kts`.

## Regenerating the Kalashtami dates
Uses the engine in `../rishipeetam-panchangam` (run `npm install` there once). From `rishipeetam-panchangam`:

    node_modules/.bin/esbuild ../rishipeetam-bhairava/tools/export_kalashtami.ts --bundle --platform=node --format=esm --outfile=<temp>/ek.mjs
    node <temp>/ek.mjs ../rishipeetam-bhairava/apps/mobile/assets/seed/kalashtami.json

Rule used: the day whose pradosha holds most of Krishna Ashtami (then nishita, then sunrise). Pandit check pending.
