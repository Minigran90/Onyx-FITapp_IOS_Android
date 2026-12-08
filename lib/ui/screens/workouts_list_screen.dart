import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

class WorkoutsListScreen extends StatelessWidget {
  const WorkoutsListScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();

    final body = Column(
      children: [
        ScreenHeader(
          title: 'Workouts',
          trailing: IconButton(
            onPressed: () => context.push('/exercises_list_screen'),
            icon: const Icon(Icons.list_alt, color: AppColors.white),
            tooltip: 'Exercises',
          ),
        ),
        Expanded(
          child: repo.workouts.isEmpty
              ? const Center(
                  child: Text('No workouts yet',
                      style: TextStyle(color: AppColors.gray)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: repo.workouts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final w = repo.workouts[i];
                    return SurfaceCard(
                      onTap: () => context
                          .push('/workout_detail/${w.id}?origin=workouts'),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.name,
                                    style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                  '${w.exerciseIds.length} exercises'
                                  '${w.selectedDay != null ? " · ${w.selectedDay}" : ""}',
                                  style: const TextStyle(
                                      color: AppColors.gray, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                context.push('/workout_preview/${w.id}'),
                            icon: const Icon(Icons.play_arrow,
                                color: AppColors.yellow),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/logic_screen'),
                  icon: const Icon(Icons.tune, color: AppColors.yellow),
                  label: const Text('Logic',
                      style: TextStyle(color: AppColors.yellow)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.surface),
                    backgroundColor: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/create_workout'),
                  icon: const Icon(Icons.add),
                  label: const Text('Create'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.yellow,
                    foregroundColor: AppColors.black,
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
