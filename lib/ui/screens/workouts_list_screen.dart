import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';
import '../components/scroll_if_overflow.dart';

/// Mirrors Android `WorkoutsListScreen.kt` (no FITpin).
class WorkoutsListScreen extends StatelessWidget {
  const WorkoutsListScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final workouts = [...repo.workouts]
      ..sort((a, b) =>
          a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()));

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              contentOnly ? 140 : 16,
            ),
            child: Column(
              children: [
                if (contentOnly) const StatusBarScrollInset(),
                ScreenHeader(
                  title: 'Workout',
                  trailing: IconButton(
                    onPressed: () => context.push('/logic_screen'),
                    icon: const Icon(Icons.auto_fix_high, color: AppColors.yellow),
                    tooltip: 'Logic',
                  ),
                ),
                // 12px gap from ScreenHeader bottom padding.
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: Material(
                          color: const Color(0x00000000),
                          child: InkWell(
                            onTap: () =>
                                context.push('/workout_templates'),
                            borderRadius: BorderRadius.circular(14),
                            child: const ActionButton(
                              text: 'Templates',
                              textSize: 14,
                              borderRadius: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: Material(
                          color: const Color(0x00000000),
                          child: InkWell(
                            onTap: () => context.push('/create_workout'),
                            borderRadius: BorderRadius.circular(14),
                            child: const ActionButton(
                              text: 'Add Workout',
                              textSize: 14,
                              borderRadius: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: workouts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'No workouts yet',
                                style: AppTypography.bodyLarge.copyWith(
                                  color: AppColors.gray,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Tap Add Workout to create your first plan.',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMedium,
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.zero,
                          physics: const ScrollIfOverflowPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 80,
                          ),
                          itemCount: workouts.length,
                          itemBuilder: (context, i) {
                            final w = workouts[i];
                            return _WorkoutItemCard(
                              workout: w,
                              onTap: () =>
                                  context.push('/workout_preview/${w.id}'),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (contentOnly) return body;
    return GradientScaffold(body: body);
  }
}

/// Mirrors Android `WorkoutItem.kt`.
class _WorkoutItemCard extends StatelessWidget {
  const _WorkoutItemCard({required this.workout, required this.onTap});

  final Workout workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x00000000),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              workout.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
