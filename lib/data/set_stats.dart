import '../models/workout_set.dart';

List<WorkoutSet> workingSets(Iterable<WorkoutSet> sets) =>
    sets.where((s) => s.isWorking).toList();

int workingSetCount(Iterable<WorkoutSet> sets) =>
    sets.where((s) => s.isWorking).length;

int workingReps(Iterable<WorkoutSet> sets) =>
    sets.where((s) => s.isWorking).fold<int>(0, (a, s) => a + s.reps);

double workingVolume(Iterable<WorkoutSet> sets, {double multiplier = 1}) =>
    sets.where((s) => s.isWorking).fold<double>(
          0,
          (a, s) => a + s.weight * s.reps * multiplier,
        );

double topWorkingWeight(Iterable<WorkoutSet> sets) {
  var top = 0.0;
  for (final s in sets) {
    if (s.isWorking && s.weight > top) top = s.weight;
  }
  return top;
}

/// Reps on the heaviest working set. Ties keep the higher rep count.
int topWorkingReps(Iterable<WorkoutSet> sets) {
  final top = topWorkingWeight(sets);
  var reps = 0;
  for (final s in sets) {
    if (s.isWorking && s.weight == top && s.reps > reps) reps = s.reps;
  }
  return reps;
}
