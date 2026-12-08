import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../utils/muscle_assets.dart';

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
            child: const Text('Missing workout',
                style: TextStyle(color: AppColors.red)),
          ),
        ),
      );
    }

    return GradientScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.white),
                ),
                Expanded(
                  child: Text(w.name,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          if (w.selectedDay != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Day: ${w.selectedDay}',
                    style: const TextStyle(color: AppColors.gray)),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: w.exerciseIds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final ex = repo.exerciseById(w.exerciseIds[i]);
                final asset = MuscleAssets.forExercise(
                    ex?.muscleGroup, ex?.secondaryMuscleGroup);
                final sets = w.exerciseSets[w.exerciseIds[i]];
                return SurfaceCard(
                  child: Row(
                    children: [
                      if (asset != null)
                        Image.asset(asset, width: 44, height: 44)
                      else
                        const Icon(Icons.fitness_center,
                            color: AppColors.yellow),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex?.name ?? 'Exercise',
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600)),
                            Text(
                              sets != null && sets.isNotEmpty
                                  ? '${sets.length} sets'
                                  : '${ex?.sets ?? 0}×${ex?.reps ?? 0}',
                              style: const TextStyle(
                                  color: AppColors.gray, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      if (w.dumbellExerciseIds.contains(w.exerciseIds[i]))
                        const Chip(
                          label: Text('DB', style: TextStyle(fontSize: 11)),
                          backgroundColor: AppColors.orange,
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: YellowButton(
              label: 'Start Workout',
              onPressed: () async {
                await repo.startSession(w);
                if (!context.mounted) return;
                context.push('/workout_session/${w.id}');
              },
            ),
          ),
        ],
      ),
    );
  }
}
