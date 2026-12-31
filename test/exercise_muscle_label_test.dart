import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_fitapp/models/exercise.dart';

void main() {
  test('muscle label joins primary and secondary with a dash', () {
    final exercise = Exercise(
      id: '1',
      name: 'Curl',
      muscleGroup: 'Arms',
      secondaryMuscleGroup: 'Biceps',
    );
    expect(exercise.muscleLabel, 'Arms - Biceps');
  });

  test('sorts by primary, then secondary, then name', () {
    final list = [
      Exercise(
        id: '3',
        name: 'Pushdown',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
      ),
      Exercise(
        id: '1',
        name: 'Hammer Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
      ),
      Exercise(
        id: '2',
        name: 'Barbell Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
      ),
      Exercise(
        id: '4',
        name: 'Bench Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
      ),
    ]..sort(Exercise.compareByMuscleThenName);

    expect(list.map((e) => e.name).toList(), [
      'Barbell Curl',
      'Hammer Curl',
      'Pushdown',
      'Bench Press',
    ]);
  });
}
