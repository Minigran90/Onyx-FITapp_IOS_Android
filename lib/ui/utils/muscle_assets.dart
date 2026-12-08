/// Maps muscle group labels to asset paths (from Android drawables).
class MuscleAssets {
  MuscleAssets._();

  static String? forPrimary(String? group) {
    if (group == null) return null;
    switch (group.trim().toLowerCase()) {
      case 'back':
        return 'assets/muscles/muscle_back_lats_center_white.png';
      case 'chest':
        return 'assets/muscles/chest_muscle_pectoralis_white.png';
      case 'arms':
        return 'assets/muscles/chest_muscles_biceps_white.png';
      case 'trapezius':
        return 'assets/muscles/back_muscle_trapezius_white.png';
      case 'legs':
        return 'assets/muscles/legs_front_quadriceps_white.png';
      case 'abs':
        return 'assets/muscles/front_chest_abs_white.png';
      default:
        return null;
    }
  }

  static String? forSecondary(String? group) {
    if (group == null) return null;
    switch (group.trim().toLowerCase()) {
      case 'upper back':
        return 'assets/muscles/back_muscle_trapezius_white.png';
      case 'lower back':
        return 'assets/muscles/muscle_back_lower_white.png';
      case 'lats':
        return 'assets/muscles/muscle_back_lats_center_white.png';
      case 'rhomboids':
        return 'assets/muscles/back_muscle_rhomboids_white.png';
      case 'deltoids':
        return 'assets/muscles/back_muscle_deltoids_white.png';
      case 'chest':
      case 'pectoralis':
        return 'assets/muscles/chest_muscle_pectoralis_white.png';
      case 'biceps':
      case 'forearms':
        return 'assets/muscles/chest_muscles_biceps_white.png';
      case 'triceps':
        return 'assets/muscles/back_muscle_triceps_white.png';
      case 'shoulders':
        return 'assets/muscles/chest_lateral_deltoids_white.png';
      case 'trapezius':
        return 'assets/muscles/back_muscle_trapezius_white.png';
      case 'quads':
      case 'quadriceps':
        return 'assets/muscles/legs_front_quadriceps_white.png';
      case 'hamstrings':
        return 'assets/muscles/legs_back_hamstrings_white.png';
      case 'calves':
        return 'assets/muscles/legs_back_calves_white.png';
      case 'glutes':
        return 'assets/muscles/legs_back_glutes_white.png';
      case 'abs':
        return 'assets/muscles/front_chest_abs_white.png';
      default:
        return null;
    }
  }

  static String? forExercise(String? primary, String? secondary) =>
      forSecondary(secondary) ?? forPrimary(primary);

  static const primaryGroups = [
    'Back',
    'Chest',
    'Arms',
    'Trapezius',
    'Legs',
    'Abs',
  ];
}
