import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/history_entry.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/home_progress_circle.dart';
import '../components/main_scaffold_with_tabs.dart';
import '../components/metric_stat.dart';

/// Default weekly goal segments — mirrors Android `FitPinHomeSync.DEFAULT_CIRCLE_PARTS`.
const int _kDefaultCircleParts = 3;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final activeId = repo.activeWorkoutId;
    final activeName = repo.activeWorkoutName;

    final weekMonday = _mondayOfWeek();
    final circleParts = _kDefaultCircleParts;
    final weeklyWorkouts = _countWorkoutsInWeek(repo.history, weekMonday);
    final streak = _calculateWeeklyStreak(repo.history, circleParts);
    final progress = circleParts > 0
        ? (weeklyWorkouts / circleParts).clamp(0.0, 1.0)
        : 0.0;
    final volumeText = _formatVolumeTons(repo.totalVolumeAll);
    final recommended = _recommendedWorkout(repo.workouts, repo.history);

    final body = Stack(
      children: [
        ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            contentOnly ? 140 : 24,
          ),
          children: [
            if (contentOnly) const StatusBarScrollInset(),
            const ScreenHeader(title: 'Home'),
            Center(
              child: HomeProgressCircle(
                progress: progress,
                value: streak,
                circleParts: circleParts,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MetricStat(
                    value: volumeText,
                    label: 'Volume',
                    valueSize: 22,
                    labelSize: 16,
                    width: 100,
                    height: 60,
                  ),
                  MetricStat(
                    value: '${repo.totalWorkouts}',
                    label: 'Workout',
                    valueSize: 22,
                    labelSize: 16,
                    width: 100,
                    height: 60,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Workout for today',
              style: AppTypography.bodyLarge.copyWith(
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 8),
            SurfaceCard(
              tone: SurfaceTone.blue,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 20,
              ),
              onTap: recommended == null
                  ? null
                  : () {
                      if (activeId != null && activeId != recommended.id) {
                        return;
                      }
                      context.push('/workout_preview/${recommended.id}');
                    },
              child: Text(
                recommended?.name.trim().isNotEmpty == true
                    ? recommended!.name
                    : '-',
                style: TextStyle(
                  color: recommended != null
                      ? AppColors.white
                      : AppColors.gray,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            BigActionButton(
              text: 'Create Workout',
              textSize: 18,
              onPressed: () => context.push('/create_workout'),
            ),
            const SizedBox(height: 12),
            BigActionButton(
              text: 'Exercise List',
              textSize: 18,
              onPressed: () => context.push('/exercises_list_screen'),
            ),
            const SizedBox(height: 32),
          ],
        ),
        if (activeId != null && activeName != null)
          Positioned(
            top: 8,
            left: 16,
            right: 16,
            child: _ActiveWorkoutBanner(
              name: activeName,
              onTap: () => context.push('/workout_session/$activeId'),
            ),
          ),
      ],
    );

    if (contentOnly) return body;
    return GradientScaffold(body: body);
  }
}

class _ActiveWorkoutBanner extends StatefulWidget {
  const _ActiveWorkoutBanner({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  State<_ActiveWorkoutBanner> createState() => _ActiveWorkoutBannerState();
}

class _ActiveWorkoutBannerState extends State<_ActiveWorkoutBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _alpha;
  bool _pulsing = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _alpha = Tween<double>(begin: 0.2, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn),
    );
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _pulsing = false);
      _controller.stop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _alpha,
      builder: (context, child) {
        final a = _pulsing ? _alpha.value : 0.6;
        return Material(
          color: AppColors.yellow.withValues(alpha: a),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Active Workout',
                    style: TextStyle(
                      color: AppColors.yellow,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

DateTime _mondayOfWeek([DateTime? date]) {
  final d = date ?? DateTime.now();
  final day = DateTime(d.year, d.month, d.day);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

DateTime? _parseHistoryDate(String raw) {
  try {
    return DateFormat('yyyy-MM-dd').parseStrict(raw.take(10));
  } catch (_) {
    return null;
  }
}

String _formatVolumeTons(double volumeKg) {
  final tons = volumeKg / 1000.0;
  if (tons % 1 == 0) return '${tons.toInt()}t';
  return '${tons.toStringAsFixed(1)}t';
}

Map<DateTime, int> _workoutsCountByWeek(List<HistoryEntry> history) {
  final result = <DateTime, int>{};
  for (final h in history) {
    final date = _parseHistoryDate(h.date);
    if (date == null) continue;
    final week = _mondayOfWeek(date);
    result[week] = (result[week] ?? 0) + 1;
  }
  return result;
}

int _countWorkoutsInWeek(List<HistoryEntry> history, DateTime weekMonday) {
  final key = DateTime(weekMonday.year, weekMonday.month, weekMonday.day);
  return _workoutsCountByWeek(history)[key] ?? 0;
}

int _calculateWeeklyStreak(List<HistoryEntry> history, int circleParts) {
  final parts = circleParts.clamp(1, 7);
  final byWeek = _workoutsCountByWeek(history);
  var week = _mondayOfWeek();
  int countFor(DateTime w) =>
      byWeek[DateTime(w.year, w.month, w.day)] ?? 0;

  if (countFor(week) < parts) {
    week = week.subtract(const Duration(days: 7));
  }
  var streak = 0;
  for (var i = 0; i < 520; i++) {
    if (countFor(week) >= parts) {
      streak++;
      week = week.subtract(const Duration(days: 7));
    } else {
      break;
    }
  }
  return math.min(streak, 999);
}

String? _normalizeWeekdayCode(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  switch (raw.trim().toLowerCase()) {
    case 'mon':
    case 'monday':
    case 'po':
    case 'pondeli':
    case 'pondělí':
      return 'Mon';
    case 'tue':
    case 'tuesday':
    case 'ut':
    case 'uty':
    case 'úterý':
      return 'Tue';
    case 'wed':
    case 'wednesday':
    case 'st':
    case 'streda':
    case 'středa':
      return 'Wed';
    case 'thu':
    case 'thursday':
    case 'ct':
    case 'ctvrtek':
    case 'čtvrtek':
      return 'Thu';
    case 'fri':
    case 'friday':
    case 'pa':
    case 'patek':
    case 'pátek':
      return 'Fri';
    case 'sat':
    case 'saturday':
    case 'so':
    case 'sobota':
      return 'Sat';
    case 'sun':
    case 'sunday':
    case 'ne':
    case 'nedele':
    case 'neděle':
      return 'Sun';
    default:
      final t = raw.trim();
      return t.length >= 3
          ? '${t[0].toUpperCase()}${t.substring(1, 3).toLowerCase()}'
          : t;
  }
}

String _currentWeekdayCode() {
  switch (DateTime.now().weekday) {
    case DateTime.monday:
      return 'Mon';
    case DateTime.tuesday:
      return 'Tue';
    case DateTime.wednesday:
      return 'Wed';
    case DateTime.thursday:
      return 'Thu';
    case DateTime.friday:
      return 'Fri';
    case DateTime.saturday:
      return 'Sat';
    default:
      return 'Sun';
  }
}

Workout? _recommendedWorkout(
  List<Workout> workouts,
  List<HistoryEntry> history,
) {
  if (workouts.isEmpty) return null;
  final currentDay = _normalizeWeekdayCode(_currentWeekdayCode());
  final lastDateByWorkout = <String, String>{};
  final sorted = [...history]..sort((a, b) => b.date.compareTo(a.date));
  for (final h in sorted) {
    lastDateByWorkout.putIfAbsent(h.workoutId, () => h.date);
  }
  final forToday = workouts
      .where((w) => _normalizeWeekdayCode(w.selectedDay) == currentDay)
      .toList();
  if (forToday.isEmpty) return workouts.first;
  if (forToday.length == 1) return forToday.first;
  forToday.sort((a, b) {
    final da = lastDateByWorkout[a.id] ?? '0000-01-01';
    final db = lastDateByWorkout[b.id] ?? '0000-01-01';
    return db.compareTo(da);
  });
  return forToday.first;
}

extension on String {
  String take(int n) => length <= n ? this : substring(0, n);
}
