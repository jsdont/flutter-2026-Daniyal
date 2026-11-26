# Practice 12

## Package choices

Checked on 26 November 2026 before adding the packages.
Six platforms below means Android, iOS, Linux, macOS, web and Windows.

- shared_preferences has verified publisher flutter.dev, version 2.5.6 from October 2026, six platforms, 160 pub points, 16 open labelled issues and a November package commit, dependencies on Flutter and its platform plugins, and a BSD-3-Clause licence, so it fits our settings. [Package](https://pub.dev/packages/shared_preferences), [issues](https://github.com/flutter/flutter/labels/p%3A%20shared_preferences), [commit](https://github.com/flutter/packages/commit/4765bd950d31784578608cfbb0c723453cc49216)
- flutter_secure_storage has verified publisher steenbakker.dev, version 11.2.0 from September 2026, six platforms, 160 pub points, 12 open repository issues and a November package commit, dependencies on Flutter, meta and platform plugins, and a BSD-3-Clause licence, so it fits the token. [Package](https://pub.dev/packages/flutter_secure_storage), [issues](https://github.com/juliansteenbakker/flutter_secure_storage/issues), [commit](https://github.com/juliansteenbakker/flutter_secure_storage/commit/10126973316682dd1bae779d86a91a501359b11b)
- path_provider has verified publisher flutter.dev, version 2.1.6 from June 2026, Android, iOS, Linux, macOS and Windows support, 160 pub points, 22 open labelled issues and a November package commit, dependencies on Flutter and platform plugins, and a BSD-3-Clause licence, so it fits our Documents files. [Package](https://pub.dev/packages/path_provider), [issues](https://github.com/flutter/flutter/labels/p%3A%20path_provider), [commit](https://github.com/flutter/packages/commit/4765bd950d31784578608cfbb0c723453cc49216)
- image_picker has verified publisher flutter.dev, version 1.2.4 from October 2026, six platforms with different camera support, 160 pub points, 88 open labelled issues and a November package commit, dependencies on Flutter and platform plugins, and Apache-2.0 and BSD-3-Clause licences, so it fits photo selection. [Package](https://pub.dev/packages/image_picker), [issues](https://github.com/flutter/flutter/labels/p%3A%20image_picker), [commit](https://github.com/flutter/packages/commit/d97c97943beb49402218669240fe53065cf91c19)
- permission_handler has verified publisher baseflow.com, version 13.0.2 from September 2026, Android, iOS, web and Windows support, 160 pub points, 130 open repository issues and a November package commit, dependencies on Flutter, meta and platform plugins, and an MIT licence, so it fits the camera permission flow. [Package](https://pub.dev/packages/permission_handler), [issues](https://github.com/Baseflow/flutter-permission-handler/issues), [commit](https://github.com/Baseflow/flutter-permission-handler/commit/0241e8165da9d1d6ae6be0736c568252e65adf7e)
- url_launcher has verified publisher flutter.dev, version 6.3.3 from October 2026, six platforms, 160 pub points, open reports such as issue 192704 and a November package commit, dependencies on Flutter and platform plugins, and a BSD-3-Clause licence, so it fits email, phone and website links. [Package](https://pub.dev/packages/url_launcher), [issue](https://github.com/flutter/flutter/issues/192704), [commit](https://github.com/flutter/packages/commit/d97c97943beb49402218669240fe53065cf91c19)

The Flutter packages share a monorepo and use labelled issues in
flutter/flutter. The commit dates were checked for each package family
directory and can include shared maintenance work. Secure storage and
permission_handler issue totals cover their whole repositories.

## Versions and the lockfile

`flutter pub add` wrote carets for the six packages, and the app lockfile
resolved `http` to 1.6.0.
`^1.2.0` accepts versions from 1.2.0 up to, but excluding, 2.0.0.
For example, it allows 1.2.1, 1.3.0 and 1.6.0, and rejects 1.1.9 and 2.0.0.
The app commits `pubspec.lock` so another machine resolves the same
tested versions. [Caret syntax](https://dart.dev/tools/pub/dependencies#caret-syntax), [application lockfiles](https://dart.dev/resources/glossary#application-package)

In a temporary project, `http: ^1.2.0` resolved to 1.6.0.
Changing it to `http: 1.2.0` and running `flutter pub get` downgraded
the lockfile to 1.2.0.
`flutter pub outdated` then showed Current and Upgradable as 1.2.0,
while Latest was still 1.6.0.
Restoring the caret and running get kept the existing lock.
`flutter pub upgrade http` selected 1.6.0 again.

The app dependency check also found `test_api` 0.7.12 with 0.7.15
available. Flutter's `flutter_test` package pins 0.7.12, so pub kept it.

The Android build exposed a compatibility problem in permission_handler
13.0.2. Its Android plugin required the unavailable `android-37` target
on this setup. The final app selects `permission_handler: ^12.0.3`
(June 2026), resolving its Android plugin to 13.0.1 and Apple plugin to
9.6.5. The latest 13.0.2
release remains the version reviewed in the initial verdict.
[Selected version](https://pub.dev/packages/permission_handler/versions/12.0.3), [upstream build issue](https://github.com/Baseflow/flutter-permission-handler/issues/1556)

## Where the data goes

Settings use SharedPreferencesAsync. Its default Android backend is
DataStore Preferences. The older SharedPreferences backend uses XML,
and iOS uses UserDefaults preferences in a plist.
Putting a token there would give it the protection of ordinary app data.
Access to backups, a rooted device or authorised debugging of a debuggable
app can expose that data. USB access still depends on the device's
security settings. [Storage backends](https://pub.dev/packages/shared_preferences), [Android app storage](https://developer.android.com/training/data-storage/app-specific), [Android backups](https://developer.android.com/identity/data/autobackup)

The token uses secure storage. On iOS, Keychain items may survive uninstall,
so uninstalling is not a reliable sign-out procedure.
Apple describes that persistence as an implementation detail that may
change. [Apple's explanation](https://developer.apple.com/forums/thread/36442)

On Android, removing the secure lock screen can invalidate Keystore keys
that require user authentication, making their encrypted data unreadable.
The default secure-storage options in this app use RSA OAEP and AES-GCM
without biometric authentication, so the exact result depends on the key
options and device. [Android Keystore behaviour](https://developer.android.com/reference/android/security/keystore/KeyGenParameterSpec.Builder#setUserAuthenticationRequired(boolean)), [default plugin options](https://pub.dev/documentation/flutter_secure_storage/latest/flutter_secure_storage/AndroidOptions/AndroidOptions.html)

The users file and avatar belong in the application's Documents directory.
The OS can clear Temporary files, while deleting the app removes its
Documents data. [Flutter file storage](https://docs.flutter.dev/cookbook/persistence/reading-writing-files)

## Permission answers

On Android 11 or newer, deny the camera request once, request it again and
deny again, then request a third time. The third request returns without
a system prompt, so the app shows its Open settings dialog.
The app handles the status returned by request().
On iOS, one camera refusal is enough for permanentlyDenied and the user
must change access in Settings. The extra Photos choice is limited, which
gives access to selected photos.
The plugin also defines restricted and provisional states.
[Permission states](https://pub.dev/documentation/permission_handler/latest/permission_handler/PermissionStatus.html)

## Checks

The temporary test project passed 21 storage, authentication and repository
checks. Preferences notified the UI before the pending write finished.
Failed writes restored the previous setting, and disposing during a write
caused no late notification. Clearing the city removed its key.

The secure-store wrapper saved, read and deleted the token. Login waited
one second and a second press did not start another save. Recreating
AuthModel from the stored token kept signedIn true. A failed secure write
kept the user signed out, and a failed delete kept the signed-in state.
GET and POST read the current token for each request. After clear, the next
request had no Authorization header.

Cache tests used actual temporary files. A fresh response saved the full
JSON, offline requests returned it with fromCache true, and a successful
retry changed fromCache to false. Missing or broken cache data led to the
Offline error. HTTP errors and malformed online JSON kept their own
errors. A disk-write failure still returned the fresh network list.
Two concurrent saves left a complete JSON file.
At startup, getAll tries the network first and reads the saved file after
a connection failure. Offline startup therefore waits for that failure,
with a ten-second request timeout.

These checks used memory preferences and secure-storage test backends.

Another 16 widget checks passed with mocked plugins. They covered the
first-frame theme, selecting a city,
returning to All cities, a saved city that is absent from the current list,
keeping the same GET request while changing settings, and rebuilding the
navigation stack after login and logout.
An invalid darkMode value opened a light login screen. A secure-storage
read failure opened login while keeping the saved dark theme.
URL tests added https to a bare hostname, kept complete http and https
addresses, rejected a broken address and ftp, and showed a SnackBar when
launchUrl returned false or threw PlatformException.
The saved list and its banner stayed visible during Retry. Another network
failure kept them, and a successful response replaced the list and removed
the banner.

A separate profile regression used real PNG files and a failed avatarPath
preference write. The existing avatar.jpg bytes stayed unchanged, the app
showed a SnackBar, and Choose photo became available again.

In the deliberate late-read experiment, the first widget frame was light.
The delayed dark setting arrived after 100 ms and the theme then became
dark. This shows why main reads the saved theme before runApp.

A temporary test version saved users through getTemporaryDirectory.
Deleting its users.json file removed the offline list, so an offline
request raised NoConnectionException. The separate Documents copy still
loaded. This experiment cleared a real test file on Windows.

Device restart and permission observations are recorded separately.
The iOS permission and Keychain answers come from documentation.
No iOS device run was performed.

## Android observations

The checks used an Android API 36.1 emulator.
Fake login succeeded and GET /users returned 200. The request had a
non-empty Bearer Authorization header, checked without printing the token.

For the camera, the first refusal showed the app's SnackBar. The second
refusal showed its Camera permission dialog. A third request showed that
dialog immediately, and Open settings opened Android App info.
`screenshot_permission_dialog.png` captures the app's dialog.

After allowing camera access in Android Settings, taking a photo with the
emulator camera saved Documents/avatar.jpg. Cancelling the gallery picker
kept the previous file unchanged, checked by its SHA-256 hash. Choosing
a test picture in Android Photo Picker changed the saved avatar bytes.

After force-stop and a new launch, the app stayed signed in. Dark mode,
the Gwenborough filter and the new profile picture were restored. The
filtered list showed only Leanne. These checks inspected the loaded
screens; the first frame was checked separately in the widget tests.

With airplane mode on and Wi-Fi off, force-stop and launch loaded the
saved list after the network failed. The Documents users.json file held
10 users. `screenshot_offline_banner.png` shows the cached list and its
banner. An offline Retry kept the list. After restoring the connection,
Retry was disabled while loading, and the list and banner stayed visible
until the successful response removed the banner.

The Android secure-storage file contained one string entry. Neither this
file nor the preferences DataStore contained the plain fake token.
The avatar path was present in preferences.
Sign out returned to Sign in and reduced secure-storage string entries
from one to zero. Force-stop and launch still opened Sign in.

The final APK was also installed after uninstalling the practice app.
Its Documents directory had no users.json. With airplane mode on and
Wi-Fi off, fake login opened the No connection message and Retry button.
There was no saved-data banner or user list.

The email link opened Gmail's welcome screen, the phone link opened the
dialler with the number, and the website link opened Chrome onboarding.
These apps were not configured, so opening a full email form or webpage
was not checked. No message was sent and no call was made.

## Run and final checks

Run these commands from the practice12 folder:

```text
flutter pub get
flutter run
```

For fake login, enter a valid email address and a password with at least
eight characters. The app accepts any values that pass these checks.

The Android debug APK built successfully and flutter analyze reported no
issues. `dart format .` ran before the native build, and the final
`dart format lib` check changed no source files.
