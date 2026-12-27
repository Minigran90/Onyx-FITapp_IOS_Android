import 'package:material_ui/material_ui.dart';

import '../../models/exercise.dart';
import '../../theme/app_colors.dart';
import '../utils/muscle_assets.dart';

/// Mirrors Android `MuscleGroupImage`.
class MuscleGroupImage extends StatelessWidget {
  const MuscleGroupImage({
    super.key,
    required this.exercise,
    this.size = 60,
  });

  final Exercise exercise;
  final double size;

  @override
  Widget build(BuildContext context) {
    return MuscleGroupImageByString(
      primary: exercise.muscleGroup,
      secondary: exercise.secondaryMuscleGroup,
      fallbackLabel: exercise.name,
      size: size,
    );
  }
}

class MuscleGroupImageByString extends StatelessWidget {
  const MuscleGroupImageByString({
    super.key,
    this.primary,
    this.secondary,
    this.fallbackLabel,
    this.size = 60,
  });

  final String? primary;
  final String? secondary;
  final String? fallbackLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = MuscleAssets.forExercise(primary, secondary);
    if (asset != null) {
      return Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    final label = (fallbackLabel ?? primary ?? '?').trim();
    final initials = label.isEmpty
        ? '?'
        : label.length == 1
            ? label.toUpperCase()
            : '${label[0].toUpperCase()}${label.substring(1, 2).toLowerCase()}';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.white,
          fontSize: size / 2.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
