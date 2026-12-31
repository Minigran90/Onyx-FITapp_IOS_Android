import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_fitapp/data/automation_applier.dart';
import 'package:onyx_fitapp/models/automation_config.dart';
import 'package:onyx_fitapp/models/exercise.dart';
import 'package:onyx_fitapp/models/workout.dart';
import 'package:onyx_fitapp/models/workout_set.dart';

void main() {
  test('autoWeightIncrease adds weight when sets/reps met', () {
    final ex = Exercise(id: 'e1', name: 'Bench', muscleGroup: 'Chest');
    final workout = Workout(
      id: 'w1',
      name: 'Push',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
        ],
      },
    );
    final automation = AutomationConfig(
      isEnabled: true,
      automationType: 'autoWeightIncrease',
      targetSets: '3',
      targetReps: '12',
      weightToAdd: '2.5',
      selectedScope: 'Celý trénink',
    );

    final updated = checkAndApplyAutomations(
      workout: workout,
      workoutExercises: [ex],
      completedSetsMap: {
        'e1': [true, true, true],
      },
      allWorkouts: [workout],
      allExercises: [ex],
      automations: [automation],
    );

    expect(updated.single.exerciseSets['e1']!.first.weight, 52.5);
  });

  test('does not apply when completed sets below target', () {
    final ex = Exercise(id: 'e1', name: 'Bench');
    final workout = Workout(
      id: 'w1',
      name: 'Push',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 10),
        ],
      },
    );
    final automation = AutomationConfig(
      isEnabled: true,
      automationType: 'autoWeightIncrease',
      targetSets: '3',
      targetReps: '12',
      weightToAdd: '2.5',
    );

    final updated = checkAndApplyAutomations(
      workout: workout,
      workoutExercises: [ex],
      completedSetsMap: {
        'e1': [true, true, true],
      },
      allWorkouts: [workout],
      allExercises: [ex],
      automations: [automation],
    );

    expect(updated.single.exerciseSets['e1']!.first.weight, 50);
  });

  test('warmup sets do not count toward automation targets', () {
    final ex = Exercise(id: 'e1', name: 'Bench', muscleGroup: 'Chest');
    final workout = Workout(
      id: 'w1',
      name: 'Push',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 30, reps: 12, kind: SetKind.warmup),
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
        ],
      },
    );
    final automation = AutomationConfig(
      isEnabled: true,
      automationType: 'autoWeightIncrease',
      targetSets: '3',
      targetReps: '12',
      weightToAdd: '2.5',
    );

    final updated = checkAndApplyAutomations(
      workout: workout,
      workoutExercises: [ex],
      completedSetsMap: {
        'e1': [true, true, true],
      },
      allWorkouts: [workout],
      allExercises: [ex],
      automations: [automation],
    );

    expect(updated.single.exerciseSets['e1']![1].weight, 50);
  });

  test('default 3x12 rule raises weight after three completed sets', () {
    final workout = Workout(
      id: 'w1',
      name: 'Push',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 40, reps: 12),
          const WorkoutSet(weight: 40, reps: 12),
          const WorkoutSet(weight: 40, reps: 12),
        ],
      },
    );

    final updated = applyDefaultThreeByTwelveIncrease(
      workout: workout,
      completedSetsMap: {
        'e1': [true, true, true],
      },
      allWorkouts: [workout],
    );

    expect(updated.single.exerciseSets['e1']!.first.weight, 42.5);
  });

  test('3x12 increase uses the weight from the completed sets', () {
    final session = Workout(
      id: 'w1',
      name: 'Push',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
          const WorkoutSet(weight: 50, reps: 12),
        ],
      },
    );
    final other = Workout(
      id: 'w2',
      name: 'Upper',
      exerciseIds: ['e1'],
      exerciseSets: {
        'e1': [
          const WorkoutSet(weight: 40, reps: 12),
          const WorkoutSet(weight: 40, reps: 12),
          const WorkoutSet(weight: 40, reps: 12),
        ],
      },
    );

    final updated = applyDefaultThreeByTwelveIncrease(
      workout: session,
      completedSetsMap: {
        'e1': [true, true, true],
      },
      allWorkouts: [session, other],
    );

    expect(updated[0].exerciseSets['e1']!.first.weight, 52.5);
    expect(updated[1].exerciseSets['e1']!.first.weight, 52.5);
  });
}
