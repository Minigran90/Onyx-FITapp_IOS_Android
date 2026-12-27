import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../models/history_entry.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/metric_stat.dart';
import '../components/muscle_group_image.dart';
import '../components/onyx_buttons.dart';
import '../components/stats_card.dart';

/// Mirrors Android `WorkoutHistoryDetailScreen.kt` Overview / Exercises.
class WorkoutHistoryDetailScreen extends StatefulWidget {
  const WorkoutHistoryDetailScreen({
    super.key,
    required this.date,
    this.workoutId,
  });

  final String date;
  final String? workoutId;

  @override
  State<WorkoutHistoryDetailScreen> createState() =>
      _WorkoutHistoryDetailScreenState();
}

class _WorkoutHistoryDetailScreenState
    extends State<WorkoutHistoryDetailScreen> {
  String _tab = 'Overview';

  String _formatWeight(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m >= 60) {
      final h = m ~/ 60;
      final rm = m % 60;
      return '${h}h ${rm}m';
    }
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppRepository repo,
    HistoryEntry entry,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete workout', style: TextStyle(color: AppColors.white)),
        content: Text(
          'Delete this workout for ${widget.date}?',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await repo.deleteHistoryEntry(widget.date, entry.workoutId);
    if (!context.mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final entry = repo.historyEntry(widget.date, widget.workoutId);
    final previous = entry == null
        ? null
        : repo.previousHistoryEntry(entry.workoutId, entry.date);

    return GradientScaffold(
      body: entry == null
          ? Column(
              children: [
                _HeaderBar(
                  title: widget.date,
                  onBack: () => context.pop(),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'No workout data found',
                      style: TextStyle(color: AppColors.gray, fontSize: 16),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(AppIcons.arrowBack,
                            color: AppColors.white),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _confirmDelete(context, repo, entry),
                        icon: const Icon(AppIcons.delete, color: AppColors.red),
                      ),
                    ],
                  ),
                ),
                Text(
                  entry.workoutName,
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineLarge,
                ),
                const SizedBox(height: 16),
                _TabSelector(
                  selected: _tab,
                  onSelect: (t) => setState(() => _tab = t),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: _tab == 'Overview'
                        ? _OverviewTab(
                            key: const ValueKey('overview'),
                            entry: entry,
                            previous: previous,
                            weightUnit: repo.weightUnit,
                            formatWeight: _formatWeight,
                            formatDuration: _formatDuration,
                          )
                        : _ExercisesTab(
                            key: const ValueKey('exercises'),
                            entry: entry,
                            previous: previous,
                            repo: repo,
                            formatWeight: _formatWeight,
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(AppIcons.arrowBack, color: AppColors.white),
          ),
          Text(title, style: AppTypography.headlineLarge.copyWith(fontSize: 22)),
        ],
      ),
    );
  }
}

class _TabSelector extends StatelessWidget {
  const _TabSelector({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label) {
      final active = selected == label;
      return Expanded(
        child: GestureDetector(
          onTap: () => onSelect(label),
          behavior: HitTestBehavior.opaque,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                gradient: active
                    ? const LinearGradient(colors: ActionButtonColors.gradient)
                    : null,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: active ? AppColors.black : AppColors.gray,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          tab('Overview'),
          tab('Exercises'),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    super.key,
    required this.entry,
    required this.previous,
    required this.weightUnit,
    required this.formatWeight,
    required this.formatDuration,
  });

  final HistoryEntry entry;
  final HistoryEntry? previous;
  final String weightUnit;
  final String Function(double) formatWeight;
  final String Function(int) formatDuration;

  @override
  Widget build(BuildContext context) {
    final allSets =
        entry.exerciseSets.values.expand((e) => e).where((s) => s.isWorking).toList();
    final totalReps = allSets.fold<int>(0, (a, s) => a + s.reps);
    final totalVolume =
        allSets.fold<double>(0, (a, s) => a + s.weight * s.reps);
    final topWeight =
        allSets.isEmpty ? 0.0 : allSets.map((s) => s.weight).reduce((a, b) => a > b ? a : b);

    final prevSets =
        previous?.exerciseSets.values.expand((e) => e).where((s) => s.isWorking).toList() ?? [];
    final prevReps = prevSets.fold<int>(0, (a, s) => a + s.reps);
    final prevVolume =
        prevSets.fold<double>(0, (a, s) => a + s.weight * s.reps);
    final prevTop = prevSets.isEmpty
        ? 0.0
        : prevSets.map((s) => s.weight).reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: MetricStat(
                value: '$totalReps',
                label: 'Reps',
                valueSize: 24,
                labelSize: 12,
                height: 72,
              ),
            ),
            Expanded(
              child: MetricStat(
                value: formatWeight(totalVolume),
                label: 'Volume ($weightUnit)',
                valueSize: 24,
                labelSize: 12,
                height: 72,
              ),
            ),
            Expanded(
              child: MetricStat(
                value: formatWeight(topWeight),
                label: 'Top',
                valueSize: 24,
                labelSize: 12,
                height: 72,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _CompareStatCard(
          title: 'Total Reps',
          value: '$totalReps',
          lastValue: previous == null ? null : '$prevReps',
          up: previous != null && totalReps > prevReps,
          down: previous != null && totalReps < prevReps,
        ),
        const SizedBox(height: 12),
        _CompareStatCard(
          title: 'Total Volume',
          value: formatWeight(totalVolume),
          lastValue: previous == null ? null : formatWeight(prevVolume),
          up: previous != null && totalVolume > prevVolume,
          down: previous != null && totalVolume < prevVolume,
        ),
        const SizedBox(height: 12),
        _CompareStatCard(
          title: 'Top Weight Lifted',
          value: formatWeight(topWeight),
          lastValue: previous == null ? null : formatWeight(prevTop),
          up: previous != null && topWeight > prevTop,
          down: previous != null && topWeight < prevTop,
        ),
        const SizedBox(height: 12),
        StatsCard(
          title: 'Duration',
          value: formatDuration(entry.elapsedSeconds),
          icon: AppIcons.schedule,
          accent: AppColors.white,
        ),
      ],
    );
  }
}

class _CompareStatCard extends StatelessWidget {
  const _CompareStatCard({
    required this.title,
    required this.value,
    required this.lastValue,
    required this.up,
    required this.down,
  });

  final String title;
  final String value;
  final String? lastValue;
  final bool up;
  final bool down;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Last Workout', style: AppTypography.bodyMedium),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastValue ?? '—',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Icon(
            up
                ? Icons.arrow_upward
                : down
                    ? Icons.arrow_downward
                    : Icons.remove,
            color: up
                ? AppColors.green
                : down
                    ? AppColors.red
                    : AppColors.gray,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _ExercisesTab extends StatelessWidget {
  const _ExercisesTab({
    super.key,
    required this.entry,
    required this.previous,
    required this.repo,
    required this.formatWeight,
  });

  final HistoryEntry entry;
  final HistoryEntry? previous;
  final AppRepository repo;
  final String Function(double) formatWeight;

  @override
  Widget build(BuildContext context) {
    final workout = repo.workoutById(entry.workoutId);
    final orderedIds = workout?.exerciseIds ?? entry.exerciseSets.keys.toList();
    final ids = [
      ...orderedIds.where(entry.exerciseSets.containsKey),
      ...entry.exerciseSets.keys.where((id) => !orderedIds.contains(id)),
    ];

    if (ids.isEmpty) {
      return Center(
        child: Text('No exercise sets', style: AppTypography.bodyMedium),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: ids.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) {
        final id = ids[i];
        final sets = entry.exerciseSets[id] ?? const <WorkoutSet>[];
        final prevSets = previous?.exerciseSets[id] ?? const <WorkoutSet>[];
        final exercise = repo.exerciseById(id);
        return _ExerciseCardReadOnly(
          exercise: exercise,
          fallbackName: id,
          sets: sets,
          previousSets: prevSets,
          formatWeight: formatWeight,
        );
      },
    );
  }
}

class _ExerciseCardReadOnly extends StatelessWidget {
  const _ExerciseCardReadOnly({
    required this.exercise,
    required this.fallbackName,
    required this.sets,
    required this.previousSets,
    required this.formatWeight,
  });

  final Exercise? exercise;
  final String fallbackName;
  final List<WorkoutSet> sets;
  final List<WorkoutSet> previousSets;
  final String Function(double) formatWeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (exercise != null)
                MuscleGroupImage(exercise: exercise!, size: 60)
              else
                MuscleGroupImageByString(
                  fallbackLabel: fallbackName,
                  size: 60,
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise?.name ?? fallbackName,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Number of sets: ${sets.length}',
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (sets.isNotEmpty) ...[
            const SizedBox(height: 8),
            const _KgRepsHeader(),
            const SizedBox(height: 4),
            for (var i = 0; i < sets.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 5),
                  child: Divider(height: 2, thickness: 2, color: AppColors.black),
                ),
              _SetRowReadOnly(
                index: i + 1,
                set: sets[i],
                previous: i < previousSets.length ? previousSets[i] : null,
                formatWeight: formatWeight,
              ),
            ],
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

class _KgRepsHeader extends StatelessWidget {
  const _KgRepsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 40),
        const SizedBox(width: 20),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'kg',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Text(
                  'reps',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 72,
                child: Text(
                  'progress',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SetRowReadOnly extends StatelessWidget {
  const _SetRowReadOnly({
    required this.index,
    required this.set,
    required this.previous,
    required this.formatWeight,
  });

  final int index;
  final WorkoutSet set;
  final WorkoutSet? previous;
  final String Function(double) formatWeight;

  IconData get _progressIcon {
    if (previous == null) return Icons.remove;
    final cur = set.weight * set.reps;
    final prev = previous!.weight * previous!.reps;
    if (cur > prev) return Icons.arrow_upward;
    if (cur < prev) return Icons.arrow_downward;
    return Icons.remove;
  }

  Color get _progressColor {
    if (previous == null) return AppColors.gray;
    final cur = set.weight * set.reps;
    final prev = previous!.weight * previous!.reps;
    if (cur > prev) return AppColors.green;
    if (cur < prev) return AppColors.red;
    return AppColors.gray;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(
              color: AppColors.gray.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            set.isWarmup ? 'W' : '$index',
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w500,
              color: set.isWarmup ? AppColors.yellow : AppColors.white,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _ValueBox(text: formatWeight(set.weight))),
              const SizedBox(
                width: 25,
                child: Text(
                  '×',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gray, fontSize: 16),
                ),
              ),
              Expanded(
                child: _ValueBox(
                  text: set.reps > 0 ? '${set.reps}' : '',
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 72,
                child: Icon(_progressIcon, color: _progressColor, size: 22),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ValueBox extends StatelessWidget {
  const _ValueBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }
}
