# Users — Practices 13 and 14

The Practice 12 directory remains the original submission. This continuation contains the architecture/tests submission and the signed Users release.

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

Demo sign-in accepts a valid email and a password of eight or more characters. The fake repository serves two users even on the first offline launch. A real build uses JSONPlaceholder and falls back to the last saved list on connection failure. **Settings → About** shows the installed version, environment, host and licences. Only debug builds offer the saved developer host override.

## Ship checklist

- [x] Final application ID and bundle ID: `kz.daniyal.users`.
- [x] Version bumped from `1.0.0+1` to `1.0.1+2` in `pubspec.yaml`.
- [x] App name and original adaptive icon: `Users`, `assets/icon.png`.
- [x] Android 12 splash: `android/app/src/main/res/values-v31/styles.xml`.
- [x] Analyzer, formatter, ten offline tests and layer checks — output below.
- [x] No `print()`; diagnostic logging gated by `kDebugMode`.
- [x] Private environment files and signing material ignored; no signing secrets in history.
- [x] Camera and Internet declared; camera and photo descriptions in `ios/Runner/Info.plist`.
- [x] HTTPS API and a ten-second timeout: `core/api/api_client.dart`.
- [x] Production APK built from `env/prod.json` — `1.0.1+2`; certificate and APK hash in `NOTES.md`.
- [x] Obfuscated arm64 APK and matching `symbols/` archived in `releases/1.0.1+2/` (outside git).
- [ ] APK installed from file on a **physical phone using mobile data**.
- [x] Android emulator: first sign-in loaded Leanne Graham; after a force-stop in airplane mode the saved list returned; denying the camera request and rotating kept Profile open.
- [x] Installed About screen: `1.0.1 (2)` · `release` · `prod` · `jsonplaceholder.typicode.com` — [Android emulator capture](docs/about-emulator.png).

[Release download](https://github.com/jsdont/flutter-2026-Daniyal/releases/tag/v1.0.1) · [Release page screenshot](screenshot_release_page.png) · [Annotated trace and signing notes](NOTES.md).

## Quality checks

```text
$ flutter analyze
No issues found!
$ dart format .
Formatted 44 files (0 changed).
$ flutter test
00:06 +10: All tests passed!
$ tool/check_layers.sh
```
