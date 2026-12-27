import '../models/history_entry.dart';
import '../models/workout_set.dart';
import 'set_stats.dart';

/// Epley estimated 1RM. Returns 0 when the set cannot produce an estimate.
double estimatedOneRm(double weight, int reps) {
  if (weight <= 0 || reps <= 0) return 0;
  if (reps == 1) return weight;
  return weight * (1 + reps / 30.0);
}

double bestEstimatedOneRm(Iterable<WorkoutSet> sets) {
  var best = 0.0;
  for (final s in sets) {
    if (!s.isWorking) continue;
    final e = estimatedOneRm(s.weight, s.reps);
    if (e > best) best = e;
  }
  return best;
}

class PlateLoad {
  const PlateLoad({
    required this.barWeight,
    required this.platesPerSide,
    required this.remainder,
  });

  final double barWeight;
  final List<double> platesPerSide;
  final double remainder;

  bool get exact => remainder.abs() < 0.001;
}

const kDefaultBarWeight = 20.0;
const kPlateSizes = <double>[25, 20, 15, 10, 5, 2.5, 1.25];

PlateLoad platesForBar(
  double totalWeight, {
  double barWeight = kDefaultBarWeight,
  List<double> plateSizes = kPlateSizes,
}) {
  var perSide = (totalWeight - barWeight) / 2;
  if (perSide < 0) {
    return PlateLoad(
      barWeight: barWeight,
      platesPerSide: const [],
      remainder: totalWeight - barWeight,
    );
  }
  final plates = <double>[];
  for (final plate in plateSizes) {
    while (perSide + 1e-9 >= plate) {
      plates.add(plate);
      perSide -= plate;
    }
  }
  return PlateLoad(
    barWeight: barWeight,
    platesPerSide: plates,
    remainder: perSide,
  );
}

class SessionPr {
  const SessionPr({
    required this.exerciseId,
    required this.label,
    required this.detail,
  });

  final String exerciseId;
  final String label;
  final String detail;
}

class ExerciseBests {
  double topWeight = 0;
  double bestE1rm = 0;
  int bestReps = 0;
}

Map<String, ExerciseBests> bestsFromHistory(
  List<HistoryEntry> history, {
  String? excludeKey,
}) {
  final bests = <String, ExerciseBests>{};
  for (final h in history) {
    if (excludeKey != null && h.key == excludeKey) continue;
    h.exerciseSets.forEach((id, sets) {
      final b = bests.putIfAbsent(id, ExerciseBests.new);
      for (final s in sets) {
        if (!s.isWorking) continue;
        if (s.weight > b.topWeight) b.topWeight = s.weight;
        if (s.reps > b.bestReps) b.bestReps = s.reps;
        final e = estimatedOneRm(s.weight, s.reps);
        if (e > b.bestE1rm) b.bestE1rm = e;
      }
    });
  }
  return bests;
}

List<SessionPr> detectSessionPrs({
  required HistoryEntry entry,
  required List<HistoryEntry> history,
  required String Function(String exerciseId) exerciseName,
  required String unit,
}) {
  final prior = bestsFromHistory(history, excludeKey: entry.key);
  final prs = <SessionPr>[];
  entry.exerciseSets.forEach((id, sets) {
    final working = workingSets(sets);
    if (working.isEmpty) return;
    final before = prior[id];
    final top = topWorkingWeight(working);
    final e1rm = bestEstimatedOneRm(working);
    final reps = working.fold<int>(0, (a, s) => s.reps > a ? s.reps : a);
    final name = exerciseName(id);
    if (top > 0 && (before == null || top > before.topWeight) && (before?.topWeight ?? 0) > 0) {
      prs.add(SessionPr(
        exerciseId: id,
        label: name,
        detail: 'Weight PR ${top.toStringAsFixed(top % 1 == 0 ? 0 : 1)} $unit',
      ));
    }
    if (e1rm > 0 &&
        (before == null || e1rm > before.bestE1rm + 0.05) &&
        (before?.bestE1rm ?? 0) > 0) {
      prs.add(SessionPr(
        exerciseId: id,
        label: name,
        detail: 'e1RM PR ${e1rm.toStringAsFixed(1)} $unit',
      ));
    }
    if (reps > 0 && (before?.bestReps ?? 0) > 0 && reps > before!.bestReps) {
      prs.add(SessionPr(
        exerciseId: id,
        label: name,
        detail: 'Rep PR $reps',
      ));
    }
  });
  return prs;
}

class ExerciseProgressPoint {
  const ExerciseProgressPoint({
    required this.date,
    required this.topWeight,
    required this.topReps,
    required this.volume,
    required this.e1rm,
  });

  final String date;
  final double topWeight;
  final int topReps;
  final double volume;
  final double e1rm;
}

List<ExerciseProgressPoint> exerciseProgress(
  List<HistoryEntry> history,
  String exerciseId,
) {
  final points = <ExerciseProgressPoint>[];
  final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
  for (final h in sorted) {
    final sets = h.exerciseSets[exerciseId];
    if (sets == null || sets.isEmpty) continue;
    final working = workingSets(sets);
    if (working.isEmpty) continue;
    points.add(
      ExerciseProgressPoint(
        date: h.date,
        topWeight: topWorkingWeight(working),
        topReps: topWorkingReps(working),
        volume: workingVolume(working),
        e1rm: bestEstimatedOneRm(working),
      ),
    );
  }
  return points;
}
