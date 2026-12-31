import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../data/training_math.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/metric_stat.dart';
import '../components/stats_card.dart';

class WorkoutStatsScreen extends StatelessWidget {
  const WorkoutStatsScreen({
    super.key,
    required this.workoutId,
    required this.elapsedSeconds,
  });

  final String workoutId;
  final int elapsedSeconds;

  String _fmtWeight(double w, String unit) {
    if (w % 1 == 0) return '${w.toInt()}$unit';
    return '${w.toStringAsFixed(1)}$unit';
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final entry = repo.historyEntry(today, workoutId) ??
        (repo.history.isNotEmpty ? repo.history.last : null);

    final workout = repo.workoutById(workoutId);
    final completed = repo.pendingCompletedSets;
    var totalSets = 0;
    var completedSets = 0;
    if (workout != null) {
      final ids = entry != null
          ? [
              for (final eid in workout.exerciseIds)
                if (entry.exerciseSets.containsKey(eid)) eid,
            ]
          : workout.exerciseIds;
      for (final eid in ids) {
        final sets = entry?.exerciseSets[eid] ??
            workout.exerciseSets[eid] ??
            const [];
        totalSets += sets.length;
        final flags = completed[eid] ?? const <bool>[];
        for (var i = 0; i < sets.length; i++) {
          if (i < flags.length && flags[i]) completedSets++;
        }
      }
    }
    // Fallback when pending flags already cleared: estimate from volume/reps presence.
    final completion = totalSets > 0
        ? (completedSets / totalSets) * 100
        : (entry != null && entry.totalReps > 0 ? 100.0 : 0.0);

    final totalReps = entry?.totalReps ?? 0;
    final totalVolume = entry?.totalVolume ?? 0;
    final topWeight = entry?.topWeight ?? 0;
    final unit = repo.weightUnit;

    // Previous same-workout history (excluding today's entry) for MetricStat deltas.
    final prior = repo.history
        .where((h) => h.workoutId == workoutId && h.key != entry?.key)
        .toList();
    final last = prior.isNotEmpty ? prior.last : null;
    final prs = entry == null
        ? const <SessionPr>[]
        : detectSessionPrs(
            entry: entry,
            history: repo.history,
            exerciseName: (id) => repo.exerciseById(id)?.name ?? id,
            unit: unit,
          );

    return GradientScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              children: [
                _CompletionCard(
                  percentage: completion,
                ),
                const SizedBox(height: 16),
                Text(
                  'Basic stats:',
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.gray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                StatsCard(
                  title: 'Total Reps',
                  value: '$totalReps',
                  subtitle: last != null
                      ? 'Last Workout: ${last.totalReps}'
                      : 'Last Workout: —',
                  accent: AppColors.white,
                ),
                const SizedBox(height: 16),
                StatsCard(
                  title: 'Total Volume',
                  value: _fmtWeight(totalVolume, unit),
                  subtitle: last != null
                      ? 'Last Workout: ${_fmtWeight(last.totalVolume, unit)}'
                      : 'Last Workout: —',
                  accent: AppColors.white,
                ),
                const SizedBox(height: 16),
                StatsCard(
                  title: 'Top weight lifted',
                  value: _fmtWeight(topWeight, unit),
                  subtitle: last != null
                      ? 'Last Workout: ${_fmtWeight(last.topWeight, unit)}'
                      : 'Last Workout: —',
                  accent: AppColors.white,
                ),
                if (prs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Personal records',
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.gray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final pr in prs) ...[
                    StatsCard(
                      title: pr.label,
                      value: pr.detail,
                      subtitle: 'New best from working sets',
                      accent: AppColors.yellow,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: MetricStat(
                        value: _fmtWeight(totalVolume, unit),
                        label: 'Volume',
                        valueSize: 22,
                      ),
                    ),
                    Expanded(
                      child: MetricStat(
                        value: '$totalReps',
                        label: 'Reps',
                        valueSize: 22,
                      ),
                    ),
                    Expanded(
                      child: MetricStat(
                        value: () {
                          final m = elapsedSeconds ~/ 60;
                          final s = elapsedSeconds % 60;
                          return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
                        }(),
                        label: 'Time',
                        valueSize: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: BigActionButton(
              text: 'Done',
              textSize: 18,
              onPressed: () async {
                await context.read<AppRepository>().applyPendingAutomations();
                if (!context.mounted) return;
                context.go('/main_tabs');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.percentage});

  final double percentage;

  @override
  Widget build(BuildContext context) {
    final pct = percentage.clamp(0.0, 100.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Completion',
                style: AppTypography.bodyLarge
                    .copyWith(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '${pct.toStringAsFixed(0)}%',
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 10,
              backgroundColor: AppColors.black,
              color: AppColors.yellow,
            ),
          ),
        ],
      ),
    );
  }
}
