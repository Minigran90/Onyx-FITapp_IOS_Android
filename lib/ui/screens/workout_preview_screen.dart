import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/muscle_group_image.dart';

class WorkoutPreviewScreen extends StatelessWidget {
  const WorkoutPreviewScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final w = repo.workoutById(workoutId);
    if (w == null) {
      return GradientScaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.pop(),
            child: const Text(
              'Missing workout',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ),
      );
    }

    final exercises = w.exerciseIds
        .map(repo.exerciseById)
        .whereType<Exercise>()
        .toList();

    double totalVolume = 0;
    for (final eid in w.exerciseIds) {
      final sets = w.exerciseSets[eid] ?? const <WorkoutSet>[];
      final mult = w.dumbellExerciseIds.contains(eid) ? 2.0 : 1.0;
      for (final s in sets) {
        if (s.isWarmup) continue;
        totalVolume += s.weight * s.reps * mult;
      }
    }

    return GradientScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      child: IconButton(
                        onPressed: () => _settings(context),
                        icon: const Icon(Icons.tune, color: AppColors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  w.name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _PreviewStatCard(
                        label: 'Total volume',
                        value: '${totalVolume.toInt()} kg',
                        color: AppColors.blue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _PreviewStatCard(
                        label: 'Exercises',
                        value: '${exercises.length}',
                        color: AppColors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const Text(
                  'Workout',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...exercises.map((exercise) {
                  final sets =
                      w.exerciseSets[exercise.id] ?? const <WorkoutSet>[];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          MuscleGroupImage(exercise: exercise, size: 52),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exercise.name,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _setsSummary(sets),
                                  style: const TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (w.dumbellExerciseIds.contains(exercise.id))
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.orange,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'DB',
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: AppColors.white,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(22),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    final active = repo.activeWorkoutId;
                    if (active != null && active != workoutId) {
                      context.go('/main_tabs');
                      return;
                    }
                    await repo.startSession(w);
                    if (!context.mounted) return;
                    context.push('/workout_session/${w.id}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start training',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _setsSummary(List<WorkoutSet> sets) {
    if (sets.isEmpty) return 'No sets defined';
    final setsCount = sets.length;
    final avgReps = sets.where((s) => s.reps > 0).isEmpty
        ? 0
        : (sets.map((s) => s.reps).where((r) => r > 0).fold(0, (a, b) => a + b) /
                sets.where((s) => s.reps > 0).length)
            .round();
    final weighted = sets.where((s) => s.weight > 0).toList();
    final avgWeight = weighted.isEmpty
        ? 0.0
        : weighted.map((s) => s.weight).fold(0.0, (a, b) => a + b) /
            weighted.length;

    if (avgWeight == 0) {
      return avgReps > 0 ? '$setsCount sets × $avgReps reps' : '$setsCount sets';
    }
    final kg = avgWeight.toStringAsFixed(1);
    return avgReps > 0
        ? '$setsCount sets × $kg kg × $avgReps reps'
        : '$setsCount sets × $kg kg';
  }

  Future<void> _settings(BuildContext context) async {
    final repo = context.read<AppRepository>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                title: const Text(
                  'Edit workout',
                  style: TextStyle(color: AppColors.white),
                ),
                leading: const Icon(Icons.edit, color: AppColors.yellow),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/workout_detail/$workoutId');
                },
              ),
              ListTile(
                title: const Text(
                  'Delete workout',
                  style: TextStyle(color: AppColors.red),
                ),
                leading: const Icon(Icons.delete_outline, color: AppColors.red),
                onTap: () async {
                  await repo.deleteWorkout(workoutId);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (context.mounted) context.pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PreviewStatCard extends StatelessWidget {
  const _PreviewStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
