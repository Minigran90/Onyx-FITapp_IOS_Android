import '../models/automation_config.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/workout_set.dart';

/// Mirrors Android [checkAndApplyAutomations] (WorkoutStatsScreen.kt).
/// Updates template weights across workouts when session targets are met.
/// [ignoreOneKg] is intentionally a no-op here (stats-only on Android).
List<Workout> checkAndApplyAutomations({
  required Workout? workout,
  required List<Exercise> workoutExercises,
  required Map<String, List<bool>> completedSetsMap,
  required List<Workout> allWorkouts,
  required List<Exercise> allExercises,
  required List<AutomationConfig> automations,
}) {
  if (workout == null) return allWorkouts;

  final enabled = automations.where((a) => a.isEnabled).toList();
  if (enabled.isEmpty) return allWorkouts;

  var workouts = List<Workout>.from(allWorkouts);
  final exerciseIdSet = allExercises.map((e) => e.id).toSet();

  final absSettingsExerciseIds = <String>{};
  for (final automation in enabled) {
    if (automation.automationType != 'absSettings') continue;
    absSettingsExerciseIds.addAll(
      _targetExerciseIds(automation, workoutExercises),
    );
  }

  for (final automation in enabled) {
    var targetIds = _targetExerciseIds(automation, workoutExercises);
    if (absSettingsExerciseIds.isNotEmpty &&
        automation.automationType != 'absSettings') {
      targetIds = targetIds.difference(absSettingsExerciseIds);
    }

    for (final exerciseId in targetIds) {
      if (!exerciseIdSet.contains(exerciseId)) continue;
      final exerciseSets = workout.exerciseSets[exerciseId];
      if (exerciseSets == null) continue;

      final targetReps = int.tryParse(automation.targetReps);
      if (targetReps == null) continue;

      final targetSets = automation.automationType == 'absSettings'
          ? 1
          : int.tryParse(automation.targetSets);
      if (targetSets == null) continue;

      final completed = completedSetsMap[exerciseId] ?? const <bool>[];
      var completedWithTargetReps = 0;
      for (var i = 0; i < exerciseSets.length; i++) {
        final isCompleted = i < completed.length && completed[i];
        if (exerciseSets[i].isWarmup) continue;
        if (isCompleted && exerciseSets[i].reps >= targetReps) {
          completedWithTargetReps++;
        }
      }

      if (completedWithTargetReps < targetSets) continue;

      final type = automation.automationType;
      if (type == 'autoWeightIncrease' || type == 'absSettings') {
        final weightToAdd = double.tryParse(automation.weightToAdd);
        if (weightToAdd == null) continue;
        final baseWeight = _qualifyingSetWeight(
          sets: exerciseSets,
          completed: completed,
          minReps: targetReps,
          needed: targetSets,
        );
        if (baseWeight == null) continue;
        workouts = _applyWeightIncrease(
          exerciseId,
          weightToAdd,
          workouts,
          baseWeight: baseWeight,
        );
      } else if (type == 'dumbbellWeightChange') {
        final weightThreshold = double.tryParse(automation.weightThreshold);
        final weightToAddBefore = double.tryParse(automation.weightToAddBefore);
        final weightToAddAfter = double.tryParse(automation.weightToAdd);
        if (weightThreshold == null ||
            weightToAddBefore == null ||
            weightToAddAfter == null) {
          continue;
        }
        final specialWeightToAdd =
            double.tryParse(automation.specialWeightToAdd) ?? 3.5;
        workouts = _applyDumbbellWeightChange(
          exerciseId: exerciseId,
          weightThreshold: weightThreshold,
          weightToAddBefore: weightToAddBefore,
          weightToAddAfter: weightToAddAfter,
          specialWeightToAdd: specialWeightToAdd,
          allWorkouts: workouts,
        );
      }
      // ignoreOneKg: stats-only on Android; no template mutation.
    }
  }

  return workouts;
}

/// Default rule: 3 completed working sets of 12+ reps raise the next weight.
List<Workout> applyDefaultThreeByTwelveIncrease({
  required Workout? workout,
  required Map<String, List<bool>> completedSetsMap,
  required List<Workout> allWorkouts,
  double weightToAdd = 2.5,
}) {
  if (workout == null) return allWorkouts;
  var workouts = List<Workout>.from(allWorkouts);
  for (final exerciseId in workout.exerciseIds) {
    final sets = workout.exerciseSets[exerciseId];
    if (sets == null) continue;
    final completed = completedSetsMap[exerciseId] ?? const <bool>[];
    final baseWeight = _qualifyingSetWeight(
      sets: sets,
      completed: completed,
      minReps: 12,
      needed: 3,
    );
    if (baseWeight == null) continue;
    workouts = _applyWeightIncrease(
      exerciseId,
      weightToAdd,
      workouts,
      baseWeight: baseWeight,
    );
  }
  return workouts;
}

Set<String> _targetExerciseIds(
  AutomationConfig automation,
  List<Exercise> workoutExercises,
) {
  switch (normalizeAutomationScope(automation.selectedScope)) {
    case kScopeFullWorkout:
      return workoutExercises.map((e) => e.id).toSet();
    case kScopeSelectedExercises:
    case kScopeRemainingExercises:
      return Set<String>.from(automation.selectedExerciseIds);
    default:
      return workoutExercises
          .where((e) => e.muscleGroup == automation.selectedScope)
          .map((e) => e.id)
          .toSet();
  }
}

double? _qualifyingSetWeight({
  required List<WorkoutSet> sets,
  required List<bool> completed,
  required int minReps,
  required int needed,
}) {
  final weights = <double>[];
  for (var i = 0; i < sets.length; i++) {
    if (sets[i].isWarmup) continue;
    final done = i < completed.length && completed[i];
    if (done && sets[i].reps >= minReps) {
      weights.add(sets[i].weight);
    }
  }
  if (weights.length < needed) return null;
  return weights.last;
}

List<Workout> _applyWeightIncrease(
  String exerciseId,
  double weightToAdd,
  List<Workout> allWorkouts, {
  required double baseWeight,
}) {
  final nextWeight = baseWeight + weightToAdd;
  return allWorkouts.map((w) {
    if (!w.exerciseIds.contains(exerciseId)) return w;
    final sets = w.exerciseSets[exerciseId];
    if (sets == null) return w;
    final updatedSets = [
      for (final set in sets)
        set.isWarmup ? set : set.copyWith(weight: nextWeight),
    ];
    final updatedExerciseSets = Map<String, List<WorkoutSet>>.from(
      w.exerciseSets,
    )..[exerciseId] = updatedSets;
    return w.copyWith(exerciseSets: updatedExerciseSets);
  }).toList();
}

List<Workout> _applyDumbbellWeightChange({
  required String exerciseId,
  required double weightThreshold,
  required double weightToAddBefore,
  required double weightToAddAfter,
  required double specialWeightToAdd,
  required List<Workout> allWorkouts,
}) {
  return allWorkouts.map((w) {
    if (!w.exerciseIds.contains(exerciseId)) return w;
    final sets = w.exerciseSets[exerciseId];
    if (sets == null) return w;
    final updatedSets = [
      for (final set in sets)
        set.isWarmup
            ? set
            : set.copyWith(
                weight:
                    set.weight +
                    (set.weight < weightThreshold
                        ? weightToAddBefore
                        : set.weight < weightThreshold + specialWeightToAdd
                        ? specialWeightToAdd
                        : weightToAddAfter),
              ),
    ];
    final updatedExerciseSets = Map<String, List<WorkoutSet>>.from(
      w.exerciseSets,
    )..[exerciseId] = updatedSets;
    return w.copyWith(exerciseSets: updatedExerciseSets);
  }).toList();
}
