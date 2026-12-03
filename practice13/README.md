# Practice 13 — Where Things Go

A Flutter directory of JSONPlaceholder users. Screens observe `UsersModel`; the model depends on the `UserRepository` interface. The HTTP implementation handles network responses and the offline cache. The fake returns two users or a controlled connection failure.

## Run

```sh
cd practice13
flutter pub get
flutter run
```

Sign in with any valid email and a password of at least eight characters. To try the fake on a first launch without a network, uncomment its import and the `FakeUserRepository()` assignment in `lib/main.dart`, and comment out the HTTP assignment there.

## What to check

- [`lib/features/users/`](lib/features/users/) — the repository interface, real and fake implementations, model and extracted list widgets.
- [`test/features/users/`](test/features/users/) — JSON parsing, status and socket errors, model state, and the widget test that presses Retry.
- [`NOTES.md`](NOTES.md) — the annotated malformed-latitude stack trace, with the exact command to reproduce it.
- [`tool/check_layers.sh`](tool/check_layers.sh) — detects misplaced HTTP or Material imports; on Windows, run it in Git Bash.

## Quality checks

```text
$ flutter analyze --no-pub
No issues found!
$ dart format .
Formatted 41 files (0 changed).
$ flutter test --no-pub
00:01 +10: All tests passed!
$ tool/check_layers.sh
```
