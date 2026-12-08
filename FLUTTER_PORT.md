# Flutter port mapping (Android Kotlin → Flutter)

Source Android app: `Onyx-FITapp`  
This project: `Onyx-FITapp_IOS_Android`

## Hard exclusions

| Android | Flutter |
|---------|---------|
| FITpin / ESP32BLE / FitPin* / PinSessionMetricsPanel | **Not ported** |
| Firebase Auth / Firestore / CloudSync / SyncQueue | **Not ported** — local auth + local store only |
| `fitpin_screen` route | **Removed** |
| BLE permissions / pin prefs / pin-assisted reps | **Removed** |

## Routes (`AppNavigation.kt` → `lib/navigation/app_router.dart`)

| Android route | Flutter path |
|---------------|--------------|
| welcome_screen | `/welcome_screen` |
| splash_screen | `/splash_screen` |
| login_screen | `/login_screen` |
| setup_screen | `/setup_screen` |
| main_tabs | `/main_tabs` (4 tabs: Home, Workouts, History, Community) |
| workout_session/{id} | `/workout_session/:workoutId` |
| workout_stats/{id}/{sec} | `/workout_stats/:workoutId/:elapsedSeconds` |
| workout_history_stats/{date} | `/workout_history_stats/:date` |
| workout_history_stats/{date}/{id} | `/workout_history_stats/:date/:workoutId` |
| exercises_list_screen | `/exercises_list_screen` |
| create_workout | `/create_workout` |
| workout_detail/{id}?origin= | `/workout_detail/:workoutId?origin=` |
| workout_preview/{id} | `/workout_preview/:workoutId` |
| profile_screen | `/profile_screen` |
| logic_screen | `/logic_screen` |
| fitpin_screen | — |

## Models

| Android | Flutter |
|---------|---------|
| `Workout.kt` | `lib/models/workout.dart` |
| `Exercise.kt` | `lib/models/exercise.dart` |
| `WorkoutSet.kt` | `lib/models/workout_set.dart` |
| `AutomationConfig` | `lib/models/automation_config.dart` |
| History stats maps | `lib/models/history_entry.dart` |

## Data

| Android | Flutter |
|---------|---------|
| `DataStoreManager` (local keys) | `lib/data/local_store.dart` |
| `WorkoutStore` | workouts inside `LocalStore` / `AppRepository` |
| FirebaseAuthManager | `AppRepository.signIn/signUp/logout` (local credentials) |

## Theme

`AppColors.kt` → `lib/theme/app_colors.dart`  
(Black, White, Surface `0xFF1E1E1E`, Gray, Red, Blue, Orange, Yellow, Green, Bronze)

## Assets

Muscle PNGs copied from Android `res/drawable/*_white.png` → `assets/muscles/`  
Brand panther → `assets/brand/panter_withoutbackground.png`

## Session

Manual weight/reps entry only. No pin-assisted reps.
