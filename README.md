# Onyx FIT

Local-only gym tracker for Android. Workouts, history, medals, and progressive overload stay on the phone.

<p>
  <img src="docs/icon.png" alt="Onyx FIT icon" width="96" />
</p>

**No Firebase. No cloud sync. No account server.**

## Screenshots

| Home | Workouts | History |
| --- | --- | --- |
| <img src="docs/screenshots/home.png" alt="Home" width="220" /> | <img src="docs/screenshots/workouts.png" alt="Workouts" width="220" /> | <img src="docs/screenshots/history.png" alt="History" width="220" /> |

| Workout preview | Exercises |
| --- | --- |
| <img src="docs/screenshots/workout-preview.png" alt="Workout preview" width="220" /> | <img src="docs/screenshots/exercises.png" alt="Exercises" width="220" /> |

## Download

1. On the phone, open [Onyx FIT 1.0](https://github.com/Minigran90/Onyx-FITapp_IOS_Android/releases/tag/v1.0.0).
2. Download `Onyx-FIT-1.0.apk`.
3. Allow install from this source, then open the file.

Direct APK: [Onyx-FIT-1.0.apk](https://github.com/Minigran90/Onyx-FITapp_IOS_Android/releases/download/v1.0.0/Onyx-FIT-1.0.apk)

Android 7.0+ (API 24). The 1.0 APK is a sideload build.

## Features

- Home streak, weekly volume, and today’s workout
- Workout plans, templates, and exercise library with muscle groups
- Session logging with sets, reps, weight, and plate calculator
- History calendar and all-time summary
- Profile, medals, and yearly training bars
- Workout Logic rules, including automatic weight increase after target sets

## Run from source

```bash
flutter pub get
flutter run
```

Release APK:

```bash
flutter build apk --release
```

Signing uses `android/key.properties` when that local file exists. Keep the keystore and `key.properties` off GitHub.

## Stack

- Flutter + Dart
- `go_router` for navigation
- `shared_preferences` + JSON for persistence
- `provider` / `ChangeNotifier` repository

## Docs

- [Install](docs/INSTALL.md)
- [Privacy](PRIVACY.md)
- [Changelog](CHANGELOG.md)
- [Flutter port notes](FLUTTER_PORT.md)

## License

[MIT](LICENSE)
