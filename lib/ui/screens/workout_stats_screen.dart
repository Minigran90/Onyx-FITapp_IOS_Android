import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class WorkoutStatsScreen extends StatelessWidget {
  const WorkoutStatsScreen({
    super.key,
    required this.workoutId,
    required this.elapsedSeconds,
  });

  final String workoutId;
  final int elapsedSeconds;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final entry = repo.historyEntry(today, workoutId) ??
        (repo.history.isNotEmpty ? repo.history.last : null);

    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;

    return GradientScaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const Text('Workout Complete',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(entry?.workoutName ?? 'Workout',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.gray)),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _stat('Volume',
                      '${(entry?.totalVolume ?? 0).toStringAsFixed(0)} ${repo.weightUnit}'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat('Reps', '${entry?.totalReps ?? 0}'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _stat('Top weight',
                      '${(entry?.topWeight ?? 0).toStringAsFixed(1)} ${repo.weightUnit}'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat(
                      'Time', '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'),
                ),
              ],
            ),
            const Spacer(),
            YellowButton(
              label: 'Done',
              onPressed: () async {
                await context.read<AppRepository>().applyPendingAutomations();
                if (!context.mounted) return;
                context.go('/main_tabs');
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => SurfaceCard(
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: AppColors.yellow,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppColors.gray)),
          ],
        ),
      );
}
