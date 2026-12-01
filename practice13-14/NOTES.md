# Users — architecture and release notes

## The planted latitude bug

User 1, Leanne Graham: `address.geo.lat = -37.3159`, a JSON number rather than the promised string. Run `flutter test tool/trace_probe.dart -r expanded` to reproduce the original failure without disabling the production error mapping. Local file prefixes below are shortened.

```text
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/geo.dart:6:37)
#1      new Address.fromJson (package:users_api/features/users/address.dart:18:16)
#2      new User.fromJson (package:users_api/features/users/user.dart:27:24)
#3      BrokenWire.getAll (tool/trace_probe.dart:14:32)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:24:21)
<asynchronous suspension>
#5      main.<anonymous closure> (tool/trace_probe.dart:20:5)
<asynchronous suspension>
#6      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:15)
<asynchronous suspension>
#7      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
<asynchronous suspension>
#8      Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
<asynchronous suspension>
```

- **Message:** the field exists but has the wrong wire type.
- **First own frame:** `geo.dart:6:37` is the string cast. It is the right place to reject a broken contract; the repository, which knows the resource, is the right place to translate the failure.
- **Path:** `UsersModel.load` awaited `getAll`, which decoded user → address → coordinates. The contract test still sees a `TypeError`; the repository test sees `BadResponseException('users: lat is not a String')`.

The model accepts its repository in the arrange step of a test. It could not be given a failing fake if it created its own HTTP client.

An extracted widget can be const and has its own element and rebuild scope.
It has a name in DevTools and can be pumped independently in a widget test.

## Version, environment and signing

`1.0.1` is the version a person reads; `+2` is the build number and must increase on every store upload. The build-time host comes only from `Env`. Debug settings can persist a runtime override; a compile-time constant cannot be reassigned. Release builds do not expose that control.

The upload keystore is outside this repository and `android/key.properties` is local. The certificate below is public; a certificate alone cannot sign an update. Per-build symbols are archived with the APK: `flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`.
