# Practice 14 — release notes

## Version, environment and signing

`1.0.1` is the version a person reads; `+2` is the build number and must increase on every store upload. The build-time host comes only from `Env`. Debug settings can persist a runtime override; a compile-time constant cannot be reassigned. Release builds do not expose that control.

The upload keystore is outside this repository and `android/key.properties` is local. The certificate below is public; a certificate alone cannot sign an update. Per-build symbols are archived with the APK: `flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`.

Installed the matching x86_64 release split from its APK on an Android emulator. Sign-in opened the live directory; airplane mode plus force-stop/relaunch restored the list with “Saved data — no connection”. Denying the system camera prompt and rotating left the Profile screen usable. [About](docs/about-emulator.png) identifies this as the production release. Installation on a physical phone over mobile data and its screenshot are still outstanding.

## Signed arm64 APK

```text
$ keytool -printcert -jarfile releases/1.0.1+2/app-arm64-v8a-release.apk
Signer #1:

Certificate #1:
Owner: CN=Daniyal, O=Users, C=KZ
Issuer: CN=Daniyal, O=Users, C=KZ
Serial number: a986dcdd7777eb76
Valid from: Tue Dec 01 16:46:32 GMT+05:00 2026 until: Sat Apr 18 16:46:32 GMT+05:00 2054
Certificate fingerprints:
	 SHA1: 68:3B:21:E4:C1:0B:00:DC:24:03:C8:09:92:D7:90:C6:40:13:6E:84
	 SHA256: 6F:C1:D8:03:7A:48:3E:91:DC:22:F0:77:39:88:4A:A0:F3:52:43:18:09:F8:D7:4F:2A:32:EA:32:19:E8:E3:6F
Signature algorithm name: SHA384withRSA
Subject Public Key Algorithm: 2048-bit RSA key
Version: 3

$ apksigner verify --print-certs app-arm64-v8a-release.apk
Signer #1 certificate DN: CN=Daniyal, O=Users, C=KZ
Signer #1 certificate SHA-256 digest: 6fc1d8037a483e91dc22f07739884aa0f352431809f8d74f2a32ea3219e8e36f
```

APK SHA-256: `3e180781974d54dd30e30598f917f04e9253bda39f2dca6a372a6663f9fcdb73`.
Size: 17902108 bytes; Dart symbols: `releases/1.0.1+2/symbols/`.
