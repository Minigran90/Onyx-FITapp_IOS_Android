/// Pre-built workout plans shown on the Templates screen.
class WorkoutTemplateExercise {
  const WorkoutTemplateExercise({
    required this.name,
    required this.muscleGroup,
    this.secondaryMuscleGroup,
    this.sets = 3,
    this.reps = 10,
  });

  final String name;
  final String muscleGroup;
  final String? secondaryMuscleGroup;
  final int sets;
  final int reps;
}

class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.exercises,
    this.selectedDay,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<WorkoutTemplateExercise> exercises;
  final String? selectedDay;
}

const List<WorkoutTemplate> kWorkoutTemplates = [
  WorkoutTemplate(
    id: 'push',
    name: 'Push',
    subtitle: 'Chest · Shoulders · Triceps',
    selectedDay: 'Mon',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Bench Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Incline Dumbbell Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Overhead Press',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Shoulders',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Lateral Raise',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Shoulders',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Tricep Pushdown',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Overhead Tricep Extension',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
        sets: 3,
        reps: 12,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'pull',
    name: 'Pull',
    subtitle: 'Back · Biceps · Traps',
    selectedDay: 'Tue',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Pull Up',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Barbell Row',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Lat Pulldown',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Seated Cable Row',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Barbell Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Hammer Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Face Pull',
        muscleGroup: 'Trapezius',
        secondaryMuscleGroup: 'Trapezius',
        sets: 3,
        reps: 15,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'legs',
    name: 'Legs',
    subtitle: 'Quads · Hamstrings · Glutes · Calves',
    selectedDay: 'Wed',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Back Squat',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Quads',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Romanian Deadlift',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Hamstrings',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Leg Press',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Quads',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Walking Lunge',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Glutes',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Leg Curl',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Hamstrings',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Calf Raise',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Calves',
        sets: 4,
        reps: 15,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'upper',
    name: 'Upper Body',
    subtitle: 'Chest · Back · Arms',
    selectedDay: 'Thu',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Bench Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Barbell Row',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Overhead Press',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Shoulders',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Lat Pulldown',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Dumbbell Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Tricep Pushdown',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
        sets: 3,
        reps: 12,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'lower',
    name: 'Lower Body',
    subtitle: 'Legs · Glutes · Core',
    selectedDay: 'Fri',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Back Squat',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Quads',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Romanian Deadlift',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Hamstrings',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Hip Thrust',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Glutes',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Leg Extension',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Quads',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Calf Raise',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Calves',
        sets: 3,
        reps: 15,
      ),
      WorkoutTemplateExercise(
        name: 'Hanging Leg Raise',
        muscleGroup: 'Abs',
        secondaryMuscleGroup: 'Abs',
        sets: 3,
        reps: 12,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'full_body',
    name: 'Full Body',
    subtitle: 'Full body · 1 day',
    selectedDay: 'Sat',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Back Squat',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Quads',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Bench Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Barbell Row',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Overhead Press',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Shoulders',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Romanian Deadlift',
        muscleGroup: 'Legs',
        secondaryMuscleGroup: 'Hamstrings',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Plank',
        muscleGroup: 'Abs',
        secondaryMuscleGroup: 'Abs',
        sets: 3,
        reps: 45,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'chest_tris',
    name: 'Chest & Triceps',
    subtitle: 'Push focus',
    selectedDay: 'Mon',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Bench Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 4,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Incline Dumbbell Press',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Cable Fly',
        muscleGroup: 'Chest',
        secondaryMuscleGroup: 'Chest',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Dips',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Skull Crusher',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Triceps',
        sets: 3,
        reps: 12,
      ),
    ],
  ),
  WorkoutTemplate(
    id: 'back_bis',
    name: 'Back & Biceps',
    subtitle: 'Pull focus',
    selectedDay: 'Tue',
    exercises: [
      WorkoutTemplateExercise(
        name: 'Deadlift',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Lower back',
        sets: 3,
        reps: 5,
      ),
      WorkoutTemplateExercise(
        name: 'Pull Up',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 8,
      ),
      WorkoutTemplateExercise(
        name: 'Seated Cable Row',
        muscleGroup: 'Back',
        secondaryMuscleGroup: 'Upper back',
        sets: 3,
        reps: 10,
      ),
      WorkoutTemplateExercise(
        name: 'Barbell Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
        sets: 3,
        reps: 12,
      ),
      WorkoutTemplateExercise(
        name: 'Hammer Curl',
        muscleGroup: 'Arms',
        secondaryMuscleGroup: 'Biceps',
        sets: 3,
        reps: 12,
      ),
    ],
  ),
];
