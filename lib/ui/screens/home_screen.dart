import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final name = repo.userName?.isNotEmpty == true ? repo.userName! : 'Athlete';
    final active = repo.activeWorkoutId;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: 'Hi, $name'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            children: [
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('This week',
                        style: TextStyle(color: AppColors.gray, fontSize: 13)),
                    const SizedBox(height: 8),
                    Text(
                      '${repo.totalWorkouts} workouts',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${repo.totalVolumeAll.toStringAsFixed(0)} ${repo.weightUnit} volume',
                      style: const TextStyle(color: AppColors.yellow),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (active != null) ...[
                SurfaceCard(
                  onTap: () => context.push('/workout_session/$active'),
                  child: Row(
                    children: [
                      const Icon(Icons.play_circle, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Resume: ${repo.activeWorkoutName ?? "Workout"}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.gray),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const Text('Quick start',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (repo.workouts.isEmpty)
                const SurfaceCard(
                  child: Text(
                    'No workouts yet. Create one in the Workouts tab.',
                    style: TextStyle(color: AppColors.gray),
                  ),
                )
              else
                ...repo.workouts.take(5).map(
                      (w) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SurfaceCard(
                          onTap: () => context.push('/workout_preview/${w.id}'),
                          child: Row(
                            children: [
                              const Icon(Icons.fitness_center,
                                  color: AppColors.yellow),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(w.name,
                                        style: const TextStyle(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                      '${w.exerciseIds.length} exercises'
                                      '${w.selectedDay != null ? " · ${w.selectedDay}" : ""}',
                                      style: const TextStyle(
                                          color: AppColors.gray, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right,
                                  color: AppColors.gray),
                            ],
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ],
    );

    if (contentOnly) return body;
    return GradientScaffold(body: body);
  }
}
