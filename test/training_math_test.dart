import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_fitapp/data/training_math.dart';
import 'package:onyx_fitapp/models/history_entry.dart';
import 'package:onyx_fitapp/models/workout_set.dart';

void main() {
  test('epley 1RM uses working sets only', () {
    expect(estimatedOneRm(100, 1), 100);
    expect(estimatedOneRm(60, 10), closeTo(80, 0.01));
    expect(
      bestEstimatedOneRm(const [
        WorkoutSet(weight: 80, reps: 5, kind: SetKind.warmup),
        WorkoutSet(weight: 60, reps: 10),
      ]),
      closeTo(80, 0.01),
    );
  });

  test('plates per side for 60kg on 20kg bar', () {
    final load = platesForBar(60);
    expect(load.platesPerSide, [20]);
    expect(load.exact, isTrue);
  });

  test('session PR ignores warmup and needs a prior best', () {
    final prior = HistoryEntry(
      date: '2026-12-01',
      workoutId: 'w1',
      workoutName: 'Push',
      totalReps: 10,
      totalVolume: 500,
      topWeight: 50,
      elapsedSeconds: 60,
      exerciseSets: {
        'e1': [const WorkoutSet(weight: 50, reps: 10)],
      },
    );
    final current = HistoryEntry(
      date: '2026-12-23',
      workoutId: 'w1',
      workoutName: 'Push',
      totalReps: 8,
      totalVolume: 440,
      topWeight: 55,
      elapsedSeconds: 60,
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 40, reps: 8, kind: SetKind.warmup),
          const WorkoutSet(weight: 55, reps: 8),
        ],
      },
    );
    final prs = detectSessionPrs(
      entry: current,
      history: [prior, current],
      exerciseName: (_) => 'Bench',
      unit: 'kg',
    );
    expect(prs.any((p) => p.detail.contains('Weight PR')), isTrue);
  });
}
