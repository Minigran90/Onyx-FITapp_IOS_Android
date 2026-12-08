# Onyx FIT (Flutter)

Cross-platform Flutter port of the Onyx Android fitness app.

**Local-only.** No Firebase, no cloud sync, no FITpin / Bluetooth.

## Run

```bash
flutter pub get
flutter run
```

## Stack

- Flutter + Dart
- `go_router` for navigation (routes mirror Android `AppNavigation.kt`, minus `fitpin_screen`)
- `shared_preferences` + JSON for persistence
- `provider` / `ChangeNotifier` repository pattern

## Docs

See [FLUTTER_PORT.md](FLUTTER_PORT.md) for Android → Flutter mapping and exclusions.
