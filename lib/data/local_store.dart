import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/automation_config.dart';
import '../models/exercise.dart';
import '../models/history_entry.dart';
import '../models/workout.dart';
import '../models/workout_set.dart';

/// Local-only persistence (shared_preferences + JSON). No Firebase / FITpin.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kFirstLaunch = 'is_first_launch';
  static const _kLoggedIn = 'is_logged_in';
  static const _kSetupDone = 'is_setup_completed';
  static const _kEmail = 'user_email';
  static const _kPassword = 'user_password';
  static const _kName = 'user_name';
  static const _kWeight = 'user_weight';
  static const _kHeight = 'user_height';
  static const _kAge = 'user_age';
  static const _kGoal = 'fitness_goal';
  static const _kLevel = 'experience_level';
  static const _kUnit = 'weight_unit';
  static const _kExercises = 'exercise_list';
  static const _kWorkouts = 'workout_list';
  static const _kHistory = 'history_entries';
  static const _kAutomations = 'automation_configs';
  static const _kActiveId = 'active_workout_id';
  static const _kActiveName = 'active_workout_name';
  static const _kActiveStart = 'active_workout_start_time';
  static const _kActiveSets = 'active_workout_sets';
  static const _kActiveCompleted = 'active_workout_completed_sets';
  static const _kSort = 'exercise_sort_type';

  // --- Auth / flags ---
  bool get isFirstLaunch => _prefs.getBool(_kFirstLaunch) ?? true;
  Future<void> setFirstLaunchCompleted() => _prefs.setBool(_kFirstLaunch, false);

  bool get isLoggedIn => _prefs.getBool(_kLoggedIn) ?? false;
  Future<void> setLoggedIn(bool v) => _prefs.setBool(_kLoggedIn, v);

  bool get isSetupCompleted => _prefs.getBool(_kSetupDone) ?? false;
  Future<void> setSetupCompleted() => _prefs.setBool(_kSetupDone, true);

  String? get email => _prefs.getString(_kEmail);
  String? get password => _prefs.getString(_kPassword);

  Future<void> saveCredentials(String email, String password) async {
    await _prefs.setString(_kEmail, email);
    await _prefs.setString(_kPassword, password);
    await _prefs.setBool(_kLoggedIn, true);
  }

  Future<void> logout() => _prefs.setBool(_kLoggedIn, false);

  // --- Profile ---
  String? get userName => _prefs.getString(_kName);
  double? get weight => double.tryParse(_prefs.getString(_kWeight) ?? '');
  double? get height => double.tryParse(_prefs.getString(_kHeight) ?? '');
  int? get age => int.tryParse(_prefs.getString(_kAge) ?? '');
  String? get fitnessGoal => _prefs.getString(_kGoal);
  String? get experienceLevel => _prefs.getString(_kLevel);
  String get weightUnit => _prefs.getString(_kUnit) ?? 'kg';

  Future<void> saveProfile({
    String? name,
    double? weight,
    double? height,
    int? age,
    String? goal,
    String? level,
    String? unit,
  }) async {
    if (name != null) await _prefs.setString(_kName, name);
    if (weight != null) await _prefs.setString(_kWeight, weight.toString());
    if (height != null) await _prefs.setString(_kHeight, height.toString());
    if (age != null) await _prefs.setString(_kAge, age.toString());
    if (goal != null) await _prefs.setString(_kGoal, goal);
    if (level != null) await _prefs.setString(_kLevel, level);
    if (unit != null) await _prefs.setString(_kUnit, unit);
  }

  // --- Exercises ---
  List<Exercise> loadExercises() {
    final raw = _prefs.getString(_kExercises);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveExercises(List<Exercise> list) =>
      _prefs.setString(_kExercises, jsonEncode(list.map((e) => e.toJson()).toList()));

  // --- Workouts ---
  List<Workout> loadWorkouts() {
    final raw = _prefs.getString(_kWorkouts);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Workout.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveWorkouts(List<Workout> list) =>
      _prefs.setString(_kWorkouts, jsonEncode(list.map((e) => e.toJson()).toList()));

  // --- History ---
  List<HistoryEntry> loadHistory() {
    final raw = _prefs.getString(_kHistory);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => HistoryEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveHistory(List<HistoryEntry> list) =>
      _prefs.setString(_kHistory, jsonEncode(list.map((e) => e.toJson()).toList()));

  // --- Automations ---
  List<AutomationConfig> loadAutomations() {
    final raw = _prefs.getString(_kAutomations);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AutomationConfig.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveAutomations(List<AutomationConfig> list) =>
      _prefs.setString(
          _kAutomations, jsonEncode(list.map((e) => e.toJson()).toList()));

  String get exerciseSortType => _prefs.getString(_kSort) ?? 'name';
  Future<void> saveExerciseSortType(String v) => _prefs.setString(_kSort, v);

  // --- Active session ---
  String? get activeWorkoutId => _prefs.getString(_kActiveId);
  String? get activeWorkoutName => _prefs.getString(_kActiveName);
  int? get activeStartTime => _prefs.getInt(_kActiveStart);

  Map<String, List<WorkoutSet>>? get activeSets {
    final raw = _prefs.getString(_kActiveSets);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(
          k,
          (v as List<dynamic>)
              .map((s) => WorkoutSet.fromJson(Map<String, dynamic>.from(s as Map)))
              .toList(),
        ));
  }

  Map<String, List<bool>>? get activeCompleted {
    final raw = _prefs.getString(_kActiveCompleted);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(
          k,
          (v as List<dynamic>).map((e) => e as bool).toList(),
        ));
  }

  Future<void> saveActiveWorkout({
    required String id,
    required String name,
    required int startTime,
    required Map<String, List<WorkoutSet>> sets,
    required Map<String, List<bool>> completed,
  }) async {
    await _prefs.setString(_kActiveId, id);
    await _prefs.setString(_kActiveName, name);
    await _prefs.setInt(_kActiveStart, startTime);
    await _prefs.setString(
      _kActiveSets,
      jsonEncode(sets.map((k, v) => MapEntry(k, v.map((s) => s.toJson()).toList()))),
    );
    await _prefs.setString(_kActiveCompleted, jsonEncode(completed));
  }

  Future<void> clearActiveWorkout() async {
    await _prefs.remove(_kActiveId);
    await _prefs.remove(_kActiveName);
    await _prefs.remove(_kActiveStart);
    await _prefs.remove(_kActiveSets);
    await _prefs.remove(_kActiveCompleted);
  }
}
