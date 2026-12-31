# Install Onyx FIT 1.0

Open [the 1.0 release](https://github.com/Minigran90/Onyx-FITapp_IOS_Android/releases/tag/v1.0.0).

## Android

1. Download `Onyx-FIT-1.0.apk`.
2. If Android asks, allow installs from the browser or Files app.
3. Open the downloaded APK and confirm Install.
4. Launch **Onyx FIT**.

## iPhone

Apple does not allow installing an IPA by tapping it in Safari.

1. Download `Onyx-FIT-1.0.ipa` from the release.
2. On a computer, install [Sideloadly](https://sideloadly.io/) or AltStore.
3. Connect the iPhone, sign in with an Apple ID, and install the IPA.
4. On the iPhone open Settings → General → VPN & Device Management and trust the developer.
5. Launch **Onyx FIT**.

A free Apple ID install lasts 7 days. Refresh it in Sideloadly or AltStore before it expires.

The first launch asks for profile setup. Training data stays on the device.

## Update

Android: install a newer APK over the existing app. Use the same signing key.

iPhone: install the newer IPA the same way as the first install.

## From source

```bash
flutter pub get
flutter run
```
