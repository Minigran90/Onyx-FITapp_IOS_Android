import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class WorkoutHistoryDetailScreen extends StatelessWidget {
  const WorkoutHistoryDetailScreen({
    super.key,
    required this.date,
    this.workoutId,
  });

  final String date;
  final String? workoutId;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final entries = workoutId != null && workoutId!.isNotEmpty
        ? [
            if (repo.historyEntry(date, workoutId) != null)
              repo.historyEntry(date, workoutId)!
          ]
        : repo.historyForDate(date);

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
                Text(date,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? const Center(
                    child: Text('No workouts this day',
                        style: TextStyle(color: AppColors.gray)))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final h = entries[i];
                      return SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.workoutName,
                                style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(
                              'Volume ${h.totalVolume.toStringAsFixed(0)} ${repo.weightUnit}'
                              ' · Reps ${h.totalReps}'
                              ' · Top ${h.topWeight.toStringAsFixed(1)}'
                              ' · ${h.elapsedSeconds ~/ 60}m',
                              style: const TextStyle(color: AppColors.gray),
                            ),
                            const SizedBox(height: 12),
                            ...h.exerciseSets.entries.map((e) {
                              final ex = repo.exerciseById(e.key);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ex?.name ?? e.key,
                                        style: const TextStyle(
                                            color: AppColors.yellow,
                                            fontWeight: FontWeight.w600)),
                                    ...e.value.asMap().entries.map((s) => Text(
                                          '  Set ${s.key + 1}: ${s.value.weight} × ${s.value.reps}',
                                          style: const TextStyle(
                                              color: AppColors.white,
                                              fontSize: 13),
                                        )),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
