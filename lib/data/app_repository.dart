import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/automation_config.dart';
import '../models/exercise.dart';
import '../models/history_entry.dart';
import '../models/workout.dart';
import '../models/workout_set.dart';
import 'automation_applier.dart';
import 'local_store.dart';
import 'workout_templates.dart';

/// ChangeNotifier hub for auth, profile, exercises, workouts, history, session.
class AppRepository extends ChangeNotifier {
  AppRepository(this._store) {
    _reload();
  }

  final LocalStore _store;

  bool ready = false;
  bool isFirstLaunch = true;
  bool isLoggedIn = false;
  bool isSetupCompleted = false;

  String? email;
  String? userName;
  double? weight;
  double? height;
  int? age;
  String? fitnessGoal;
  String? experienceLevel;
  String weightUnit = 'kg';
  int restSeconds = 90;
  int warmupRestSeconds = 45;
  double barWeight = 20;

  List<Exercise> exercises = [];
  List<Workout> workouts = [];
  List<HistoryEntry> history = [];
  List<AutomationConfig> automations = [];

  String? activeWorkoutId;
  String? activeWorkoutName;
  int? activeStartTime;
  Map<String, List<WorkoutSet>> activeSets = {};
  Map<String, List<bool>> activeCompleted = {};

  /// Held until Workout Stats Done (Android PendingSessionResult).
  String? pendingAutomationWorkoutId;
  Map<String, List<bool>> pendingCompletedSets = {};

  void _reload() {
    isFirstLaunch = _store.isFirstLaunch;
    isLoggedIn = _store.isLoggedIn;
    isSetupCompleted = _store.isSetupCompleted;
    email = _store.email;
    userName = _store.userName;
    weight = _store.weight;
    height = _store.height;
    age = _store.age;
    fitnessGoal = _store.fitnessGoal;
    experienceLevel = _store.experienceLevel;
    weightUnit = _store.weightUnit;
    restSeconds = _store.restSeconds;
    warmupRestSeconds = _store.warmupRestSeconds;
    barWeight = _store.barWeight;
    exercises = _store.loadExercises();
    workouts = _store.loadWorkouts();
    history = _store.loadHistory();
    automations = _store.loadAutomations();
    activeWorkoutId = _store.activeWorkoutId;
    activeWorkoutName = _store.activeWorkoutName;
    activeStartTime = _store.activeStartTime;
    activeSets = _store.activeSets ?? {};
    activeCompleted = _store.activeCompleted ?? {};
    ready = true;
    notifyListeners();
  }

  Future<void> completeFirstLaunch() async {
    await _store.setFirstLaunchCompleted();
    isFirstLaunch = false;
    notifyListeners();
  }

  /// Skip auth — mark session active and leave welcome/first-launch.
  Future<void> enterApp() async {
    await _store.setLoggedIn(true);
    await _store.setFirstLaunchCompleted();
    isLoggedIn = true;
    isFirstLaunch = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.logout();
    isLoggedIn = false;
    notifyListeners();
  }

  Future<void> completeSetup({
    required String name,
    required double weight,
    required double height,
    required int age,
    required String goal,
    required String level,
    required String unit,
  }) async {
    await _store.saveProfile(
      name: name,
      weight: weight,
      height: height,
      age: age,
      goal: goal,
      level: level,
      unit: unit,
    );
    await _store.setSetupCompleted();
    userName = name;
    this.weight = weight;
    this.height = height;
    this.age = age;
    fitnessGoal = goal;
    experienceLevel = level;
    weightUnit = unit;
    isSetupCompleted = true;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    double? weight,
    double? height,
    int? age,
    String? goal,
    String? level,
    String? unit,
  }) async {
    await _store.saveProfile(
      name: name,
      weight: weight,
      height: height,
      age: age,
      goal: goal,
      level: level,
      unit: unit,
    );
    if (name != null) userName = name;
    if (weight != null) this.weight = weight;
    if (height != null) this.height = height;
    if (age != null) this.age = age;
    if (goal != null) fitnessGoal = goal;
    if (level != null) experienceLevel = level;
    if (unit != null) weightUnit = unit;
    notifyListeners();
  }

  /// Alias used by Profile edit sheet (mirrors DataStore `saveProfile`).
  Future<void> saveProfile({
    String? name,
    double? weight,
    double? height,
    int? age,
    String? goal,
    String? level,
    String? unit,
  }) =>
      updateProfile(
        name: name,
        weight: weight,
        height: height,
        age: age,
        goal: goal,
        level: level,
        unit: unit,
      );

  // --- Exercises ---
  Future<void> saveExercise(Exercise e) async {
    final i = exercises.indexWhere((x) => x.id == e.id);
    if (i >= 0) {
      exercises[i] = e;
    } else {
      exercises = [...exercises, e];
    }
    await _store.saveExercises(exercises);
    notifyListeners();
  }

  Future<void> deleteExercise(String id) async {
    exercises = exercises.where((e) => e.id != id).toList();
    await _store.saveExercises(exercises);
    notifyListeners();
  }

  Future<void> saveTrainingSettings({
    int? restSeconds,
    int? warmupRestSeconds,
    double? barWeight,
  }) async {
    await _store.saveTrainingSettings(
      restSeconds: restSeconds,
      warmupRestSeconds: warmupRestSeconds,
      barWeight: barWeight,
    );
    if (restSeconds != null) this.restSeconds = restSeconds;
    if (warmupRestSeconds != null) this.warmupRestSeconds = warmupRestSeconds;
    if (barWeight != null) this.barWeight = barWeight;
    notifyListeners();
  }

  Future<void> reloadFromStore() async {
    _reload();
  }

  LocalStore get store => _store;

  Exercise? exerciseById(String id) {
    try {
      return exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Workouts ---
  Future<void> saveWorkout(Workout w) async {
    final i = workouts.indexWhere((x) => x.id == w.id);
    if (i >= 0) {
      workouts[i] = w;
    } else {
      workouts = [...workouts, w];
    }
    await _store.saveWorkouts(workouts);
    notifyListeners();
  }

  /// Creates a workout from a template. Reuses exercises by name (case-insensitive)
  /// and creates any missing ones. Seeds empty-weight sets with template reps.
  Future<Workout> createWorkoutFromTemplate(WorkoutTemplate template) async {
    final ids = <String>[];
    final sets = <String, List<WorkoutSet>>{};
    var nextExercises = [...exercises];

    for (final te in template.exercises) {
      final key = te.name.trim().toLowerCase();
      final existingIndex = nextExercises.indexWhere(
        (e) => e.name.trim().toLowerCase() == key,
      );
      late final Exercise exercise;
      if (existingIndex >= 0) {
        exercise = nextExercises[existingIndex];
      } else {
        exercise = Exercise(
          name: te.name,
          sets: te.sets,
          reps: te.reps,
          muscleGroup: te.muscleGroup,
          secondaryMuscleGroup: te.secondaryMuscleGroup,
        );
        nextExercises = [...nextExercises, exercise];
      }
      ids.add(exercise.id);
      sets[exercise.id] = List.generate(
        te.sets.clamp(1, 12),
        (_) => WorkoutSet(weight: 0, reps: te.reps),
      );
    }

    exercises = nextExercises;
    await _store.saveExercises(exercises);

    final workout = Workout(
      name: template.name,
      exerciseIds: ids,
      exerciseSets: sets,
      selectedDay: template.selectedDay,
    );
    await saveWorkout(workout);
    return workout;
  }

  Future<void> deleteWorkout(String id) async {
    workouts = workouts.where((w) => w.id != id).toList();
    await _store.saveWorkouts(workouts);
    notifyListeners();
  }

  Workout? workoutById(String id) {
    try {
      return workouts.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Automations ---
  Future<void> saveAutomations(List<AutomationConfig> list) async {
    automations = list;
    await _store.saveAutomations(list);
    notifyListeners();
  }

  Future<void> saveWorkoutsList(List<Workout> list) async {
    workouts = list;
    await _store.saveWorkouts(list);
    notifyListeners();
  }

  /// Apply enabled automations after Workout Stats Done (same timing as Android).
  Future<void> applyPendingAutomations() async {
    final workoutId = pendingAutomationWorkoutId;
    final completed = pendingCompletedSets;
    pendingAutomationWorkoutId = null;
    pendingCompletedSets = {};
    if (workoutId == null || completed.isEmpty) return;

    final workout = workoutById(workoutId);
    if (workout == null) return;

    final workoutExercises = [
      for (final id in workout.exerciseIds)
        if (exerciseById(id) != null) exerciseById(id)!,
    ];

    var updated = checkAndApplyAutomations(
      workout: workout,
      workoutExercises: workoutExercises,
      completedSetsMap: completed,
      allWorkouts: workouts,
      allExercises: exercises,
      automations: automations,
    );
    final hasEnabledIncrease = automations.any(
      (a) => a.isEnabled && a.automationType == 'autoWeightIncrease',
    );
    if (!hasEnabledIncrease) {
      updated = applyDefaultThreeByTwelveIncrease(
        workout: workout,
        completedSetsMap: completed,
        allWorkouts: updated,
      );
    }
    await saveWorkoutsList(updated);
  }

  // --- Session ---
  Future<void> startSession(Workout workout) async {
    final sets = <String, List<WorkoutSet>>{};
    final completed = <String, List<bool>>{};
    for (final eid in workout.exerciseIds) {
      final template = workout.exerciseSets[eid];
      if (template != null && template.isNotEmpty) {
        sets[eid] = List.of(template);
      } else {
        final ex = exerciseById(eid);
        final n = (ex?.sets ?? 0) > 0 ? ex!.sets : 3;
        sets[eid] = List.generate(n, (_) => const WorkoutSet());
      }
      completed[eid] = List.filled(sets[eid]!.length, false);
    }
    final start = DateTime.now().millisecondsSinceEpoch;
    await _store.saveActiveWorkout(
      id: workout.id,
      name: workout.name,
      startTime: start,
      sets: sets,
      completed: completed,
    );
    activeWorkoutId = workout.id;
    activeWorkoutName = workout.name;
    activeStartTime = start;
    activeSets = sets;
    activeCompleted = completed;
    notifyListeners();
  }

  Future<void> updateSessionSets({
    required Map<String, List<WorkoutSet>> sets,
    required Map<String, List<bool>> completed,
  }) async {
    activeSets = sets;
    activeCompleted = completed;
    if (activeWorkoutId != null && activeWorkoutName != null && activeStartTime != null) {
      await _store.saveActiveWorkout(
        id: activeWorkoutId!,
        name: activeWorkoutName!,
        startTime: activeStartTime!,
        sets: sets,
        completed: completed,
      );
    }
    notifyListeners();
  }

  Future<HistoryEntry> finishSession() async {
    final id = activeWorkoutId ?? '';
    final name = activeWorkoutName ?? 'Workout';
    final start = activeStartTime ?? DateTime.now().millisecondsSinceEpoch;
    final elapsed = ((DateTime.now().millisecondsSinceEpoch - start) / 1000).round();
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());

    var totalReps = 0;
    var totalVolume = 0.0;
    var topWeight = 0.0;
    final workout = workoutById(id);
    for (final entry in activeSets.entries) {
      final isDumbell = workout?.dumbellExerciseIds.contains(entry.key) ?? false;
      final done = activeCompleted[entry.key] ?? [];
      for (var i = 0; i < entry.value.length; i++) {
        if (i < done.length && !done[i]) continue;
        final s = entry.value[i];
        if (s.isWarmup) continue;
        final w = isDumbell ? s.weight * 2 : s.weight;
        totalReps += s.reps;
        totalVolume += w * s.reps;
        if (w > topWeight) topWeight = w;
      }
    }

    final entry = HistoryEntry(
      date: date,
      workoutId: id,
      workoutName: name,
      totalReps: totalReps,
      totalVolume: totalVolume,
      topWeight: topWeight,
      elapsedSeconds: elapsed,
      exerciseSets: Map.from(activeSets),
    );
    history = [...history.where((h) => h.key != entry.key), entry];
    await _store.saveHistory(history);

    // Persist last sets into workout template. Keep template sets for
    // exercises skipped in this session so removal stays session-only.
    if (workout != null) {
      await saveWorkout(
        workout.copyWith(
          exerciseSets: {
            ...workout.exerciseSets,
            ...activeSets,
          },
        ),
      );
    }
    await _propagateWeightsToSameExercises(activeSets, exceptWorkoutId: id);

    // Keep completion flags for automations on Stats Done (not mid-session).
    pendingAutomationWorkoutId = id;
    pendingCompletedSets = {
      for (final e in activeCompleted.entries) e.key: List<bool>.from(e.value),
    };

    await _store.clearActiveWorkout();
    activeWorkoutId = null;
    activeWorkoutName = null;
    activeStartTime = null;
    activeSets = {};
    activeCompleted = {};
    notifyListeners();
    return entry;
  }

  Future<void> discardSession() async {
    await _store.clearActiveWorkout();
    activeWorkoutId = null;
    activeWorkoutName = null;
    activeStartTime = null;
    activeSets = {};
    activeCompleted = {};
    notifyListeners();
  }

  List<HistoryEntry> historyForDate(String date) =>
      history.where((h) => h.date == date).toList();

  HistoryEntry? historyEntry(String date, String? workoutId) {
    if (workoutId != null && workoutId.isNotEmpty) {
      try {
        return history.firstWhere((h) => h.date == date && h.workoutId == workoutId);
      } catch (_) {}
    }
    final day = historyForDate(date);
    return day.isEmpty ? null : day.first;
  }

  HistoryEntry? lastHistoryForWorkout(String workoutId) {
    final prior = history.where((h) => h.workoutId == workoutId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return prior.isEmpty ? null : prior.first;
  }

  HistoryEntry? previousHistoryEntry(String workoutId, String beforeDate) {
    final prior = history
        .where((h) =>
            h.workoutId == workoutId && h.date.compareTo(beforeDate) < 0)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return prior.isEmpty ? null : prior.first;
  }

  /// Last performed sets for this exercise across any workout.
  List<WorkoutSet> previousSetsForExercise(
    String exerciseId, {
    required String beforeOrOnDate,
    String? excludeWorkoutId,
  }) {
    final prior = <HistoryEntry>[];
    for (final entry in history) {
      final sets = entry.exerciseSets[exerciseId];
      if (sets == null || sets.isEmpty) continue;
      final cmp = entry.date.compareTo(beforeOrOnDate);
      if (cmp > 0) continue;
      if (cmp == 0 &&
          excludeWorkoutId != null &&
          entry.workoutId == excludeWorkoutId) {
        continue;
      }
      prior.add(entry);
    }
    prior.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return history.indexOf(b).compareTo(history.indexOf(a));
    });
    if (prior.isEmpty) return const [];
    return prior.first.exerciseSets[exerciseId] ?? const [];
  }

  Future<void> _propagateWeightsToSameExercises(
    Map<String, List<WorkoutSet>> sourceSets, {
    required String exceptWorkoutId,
  }) async {
    var changed = false;
    final next = <Workout>[];
    for (final workout in workouts) {
      if (workout.id == exceptWorkoutId) {
        next.add(workout);
        continue;
      }
      final updatedSets = Map<String, List<WorkoutSet>>.from(workout.exerciseSets);
      var touched = false;
      for (final eid in workout.exerciseIds) {
        final source = sourceSets[eid];
        if (source == null || source.isEmpty) continue;
        final current = List<WorkoutSet>.of(updatedSets[eid] ?? const []);
        if (current.isEmpty) {
          updatedSets[eid] = [
            for (final set in source) set.copyWith(),
          ];
        } else {
          updatedSets[eid] = [
            for (var i = 0; i < current.length; i++)
              current[i].copyWith(
                weight: (i < source.length ? source[i] : source.last).weight,
              ),
          ];
        }
        touched = true;
      }
      if (touched) {
        changed = true;
        next.add(workout.copyWith(exerciseSets: updatedSets));
      } else {
        next.add(workout);
      }
    }
    if (!changed) return;
    workouts = next;
    await _store.saveWorkouts(workouts);
    notifyListeners();
  }

  Future<void> deleteHistoryEntry(String date, String? workoutId) async {
    if (workoutId != null && workoutId.isNotEmpty) {
      history = history
          .where((h) => !(h.date == date && h.workoutId == workoutId))
          .toList();
    } else {
      history = history.where((h) => h.date != date).toList();
    }
    await _store.saveHistory(history);
    notifyListeners();
  }

  Set<DateTime> get workoutDates {
    return history
        .map((h) {
          final p = h.date.split('-');
          if (p.length != 3) return null;
          return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
        })
        .whereType<DateTime>()
        .toSet();
  }

  double get totalVolumeAll =>
      history.fold(0.0, (a, h) => a + h.totalVolume);

  int get totalWorkouts => history.length;
}
