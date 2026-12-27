import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../data/training_math.dart';
import '../../models/exercise.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/muscle_group_image.dart';

class ExerciseProgressScreen extends StatelessWidget {
  const ExerciseProgressScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final exercise = repo.exerciseById(exerciseId);
    final sessions = exerciseProgress(repo.history, exerciseId);
    final unit = repo.weightUnit;
    final best = sessions.isEmpty
        ? null
        : sessions
            .map((p) => p.topWeight)
            .reduce((a, b) => a > b ? a : b);
    final last = sessions.isEmpty ? null : sessions.last;

    return GradientScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(AppIcons.arrowBack, color: AppColors.white),
                ),
                if (exercise != null) ...[
                  MuscleGroupImage(exercise: exercise, size: 40),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise?.name ?? 'Exercise',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLarge.copyWith(fontSize: 22),
                      ),
                      if (_muscleLabel(exercise) != null)
                        Text(
                          _muscleLabel(exercise)!,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.yellow,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Text(
                      'No working sets logged yet',
                      style: TextStyle(color: AppColors.gray),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'Best',
                              value: '${best!.toStringAsFixed(1)} $unit',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Last',
                              value:
                                  '${last!.topWeight.toStringAsFixed(1)} $unit',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Sessions',
                              value: '${sessions.length}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (final p in sessions.reversed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SurfaceCard(
                            tone: SurfaceTone.blue,
                            borderRadius: 14,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _formatDate(p.date),
                                        style: AppTypography.bodyLarge,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${p.topReps} reps',
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${p.topWeight.toStringAsFixed(1)} $unit',
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: AppColors.yellow,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: SurfaceTone.lime,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.gray,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return DateFormat.yMMMd().format(parsed);
}

String? _muscleLabel(Exercise? exercise) {
  final primary = exercise?.muscleGroup?.trim();
  if (primary == null || primary.isEmpty) return null;
  return primary;
}
