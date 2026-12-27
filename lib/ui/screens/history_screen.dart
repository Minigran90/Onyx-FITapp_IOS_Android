import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../models/history_entry.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/calendar_day_cell.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';
import '../components/muscle_group_image.dart';
import '../components/scroll_if_overflow.dart';
import '../components/stats_card.dart';
import '../utils/muscle_assets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    this.contentOnly = false,
    this.initialMonth,
  });

  final bool contentOnly;
  /// When set (e.g. from Profile year bars), open on this month.
  final DateTime? initialMonth;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _month;
  late DateTime _selectedDate;

  static const _cellSize = 40.0;
  static const _daySpacing = 4.0;
  static const _daysOfWeek = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  static const _muscleCatalog = <(String label, String? primary, String? secondary)>[
    ('Chest', 'Chest', null),
    ('Abs', 'Abs', null),
    ('Arms', 'Arms', null),
    ('Triceps', null, 'Triceps'),
    ('Lats', null, 'Lats'),
    ('Trapezius', 'Trapezius', null),
    ('Lower back', null, 'Lower back'),
    ('Rhomboids', null, 'Rhomboids'),
    ('Deltoids', null, 'Shoulders'),
    ('Deltoids (back)', null, 'Deltoids'),
    ('Quadriceps', null, 'Quadriceps'),
    ('Hamstrings', null, 'Hamstrings'),
    ('Glutes', null, 'Glutes'),
    ('Calves', null, 'Calves'),
  ];

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    final seed = widget.initialMonth;
    _month = DateTime(seed?.year ?? n.year, seed?.month ?? n.month);
    final sameMonth = seed != null &&
        seed.year == n.year &&
        seed.month == n.month;
    _selectedDate = sameMonth || seed == null
        ? DateTime(n.year, n.month, n.day)
        : DateTime(_month.year, _month.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final summary = _buildSummary(repo);
    final dateToWorkouts = _dateToWorkoutsMap(repo.history);
    final workoutDateSet = {
      for (final d in repo.workoutDates) _dateOnly(d),
    };
    final topMuscles =
        _topMuscleItems(repo, DateTime.now().subtract(const Duration(days: 7)));
    final selectedKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final selectedWorkouts = dateToWorkouts[selectedKey] ?? const <HistoryEntry>[];
    final monthDays = _monthDays(_month);
    final weekDaysList = <List<DateTime>>[];
    for (var i = 0; i < monthDays.length; i += 7) {
      weekDaysList.add(monthDays.sublist(i, math.min(i + 7, monthDays.length)));
    }
    final weekBadgeFlags = weekDaysList
        .map(
          (week) =>
              week.where((d) => workoutDateSet.contains(_dateOnly(d))).length >=
              3,
        )
        .toList();
    // Avoid DateFormat locale that needs explicit init — use device default.
    final monthTitle = DateFormat.yMMMM().format(_month);
    final monthStart = DateTime(_month.year, _month.month, 1);
    final monthEnd = DateTime(_month.year, _month.month + 1, 0);
    final daysInMonth = monthEnd.day;
    final trainingDays =
        _trainingDaysInRange(repo.history, monthStart, monthEnd);
    final monthVolume = _volumeInRange(repo.history, monthStart, monthEnd);
    final monthSets = _setsInRange(repo.history, monthStart, monthEnd);
    final monthPrs = _prsInRange(repo.history, monthStart, monthEnd);

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            physics: const ScrollIfOverflowPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              widget.contentOnly ? 140 : 24,
            ),
            children: [
              if (widget.contentOnly) const StatusBarScrollInset(),
              const ScreenHeader(title: 'History'),
              _CalendarMonthHeader(
                title: monthTitle,
                onPrev: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1);
                }),
                onNext: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1);
                }),
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                tone: SurfaceTone.blue,
                borderRadius: 18,
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                child: _buildCalendarGrid(
                  weekDaysList: weekDaysList,
                  weekBadgeFlags: weekBadgeFlags,
                  workoutDateSet: workoutDateSet,
                ),
              ),
              const SizedBox(height: 18),
              _LastMonthCard(
                volumeTons: monthVolume / 1000.0,
                sets: monthSets,
                prs: monthPrs,
                daysDone: trainingDays,
                daysWindow: daysInMonth,
              ),
              const SizedBox(height: 18),
              Text(
                DateFormat.MMMEd().format(_selectedDate),
                style: AppTypography.titleLarge.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 10),
              if (selectedWorkouts.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: AppColors.blueCardGradient,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: const Text(
                    'There is no record for this day',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ...selectedWorkouts.map((h) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: const Color(0x00000000),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.push(
                          '/workout_history_stats/${h.date}/${h.workoutId}',
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: AppColors.mintCardGradient,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.outlineMint),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.workoutName,
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${h.totalReps} reps · ${h.totalVolume.toInt()} ${repo.weightUnit}',
                                        style: const TextStyle(
                                          color: AppColors.orange,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  AppIcons.bolt,
                                  color: AppColors.yellow,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 22),
              Text(
                'All Time Summary',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _AllTimeSummaryGrid(summary: summary, unit: repo.weightUnit),
              const SizedBox(height: 22),
              _WeeklySetCounterCard(items: topMuscles),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ],
    );

    if (widget.contentOnly) return body;
    return GradientScaffold(body: body);
  }

  Widget _buildCalendarGrid({
    required List<List<DateTime>> weekDaysList,
    required List<bool> weekBadgeFlags,
    required Set<DateTime> workoutDateSet,
  }) {
    final today = _dateOnly(DateTime.now());
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 22, height: _cellSize),
            const SizedBox(width: _daySpacing),
            ..._daysOfWeek.map(
              (d) => Expanded(
                child: SizedBox(
                  height: _cellSize,
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(
                        color: AppColors.gray,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (var weekIndex = 0; weekIndex < weekDaysList.length; weekIndex++) ...[
          if (weekIndex > 0) const SizedBox(height: _daySpacing),
          Builder(
            builder: (context) {
              final weekDays = weekDaysList[weekIndex];
              final hasWeekBadge = weekBadgeFlags[weekIndex];
              final hasPrev = weekIndex > 0 && weekBadgeFlags[weekIndex - 1];
              final hasNext = weekIndex < weekBadgeFlags.length - 1 &&
                  weekBadgeFlags[weekIndex + 1];
              final badgeRadius = _cellSize / 2;
              final BorderRadius badgeShape;
              if (hasPrev && hasNext) {
                badgeShape = BorderRadius.zero;
              } else if (hasPrev) {
                badgeShape = BorderRadius.vertical(
                  bottom: Radius.circular(badgeRadius),
                );
              } else if (hasNext) {
                badgeShape = BorderRadius.vertical(
                  top: Radius.circular(badgeRadius),
                );
              } else {
                badgeShape = BorderRadius.circular(badgeRadius);
              }

              return Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: _cellSize,
                    child: Center(
                      child: hasWeekBadge
                          ? Container(
                              width: 22,
                              height: _cellSize,
                              decoration: BoxDecoration(
                                color: AppColors.orange,
                                borderRadius: badgeShape,
                              ),
                              child: const Icon(
                                AppIcons.localFireDepartment,
                                color: AppColors.black,
                                size: 14,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: _daySpacing),
                  ...weekDays.map((date) {
                    final isCurrentMonth = date.month == _month.month;
                    final dayOnly = _dateOnly(date);
                    return Expanded(
                      child: Center(
                        child: CalendarDayCell(
                          day: date.day,
                          isToday: dayOnly == today,
                          isSelected: dayOnly == _selectedDate,
                          isCurrentMonth: isCurrentMonth,
                          hasWorkout: workoutDateSet.contains(dayOnly),
                          cellSize: _cellSize,
                          onTap: () => setState(() => _selectedDate = dayOnly),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _LastMonthCard extends StatelessWidget {
  const _LastMonthCard({
    required this.volumeTons,
    required this.sets,
    required this.prs,
    required this.daysDone,
    required this.daysWindow,
  });

  final double volumeTons;
  final int sets;
  final int prs;
  final int daysDone;
  final int daysWindow;

  String get _volumeLabel {
    if (volumeTons <= 0) return '0 t';
    if (volumeTons % 1 == 0) return '${volumeTons.toInt()} t';
    return '${volumeTons.toStringAsFixed(1)} t';
  }

  @override
  Widget build(BuildContext context) {
    final window = daysWindow.clamp(1, 90);
    final progress = (daysDone / window).clamp(0.0, 1.0);

    return SurfaceCard(
      tone: SurfaceTone.mint,
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last month',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _MonthStatRow(label: 'VOLUME', value: _volumeLabel),
                    const SizedBox(height: 12),
                    _MonthStatRow(label: 'SETS', value: '$sets'),
                    const SizedBox(height: 12),
                    _MonthStatRow(label: 'PRS', value: '$prs'),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 88,
                child: Column(
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CustomPaint(
                        painter: _DaysRingPainter(progress: progress),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$daysDone/$window days',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.gray,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthStatRow extends StatelessWidget {
  const _MonthStatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.gray,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DaysRingPainter extends CustomPainter {
  _DaysRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = AppColors.surfaceHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..shader = AppColors.accentGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _DaysRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CalendarMonthHeader extends StatelessWidget {
  const _CalendarMonthHeader({
    required this.title,
    required this.onPrev,
    required this.onNext,
  });

  final String title;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.yellow, AppColors.orange],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              onPressed: onPrev,
              icon: const Icon(AppIcons.chevronLeft, color: AppColors.black),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(AppIcons.chevronRight, color: AppColors.black),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistorySummary {
  const _HistorySummary({
    required this.totalWorkouts,
    required this.totalReps,
    required this.averageWeight,
    required this.totalVolume,
    required this.thisWeekVolume,
  });

  final int totalWorkouts;
  final int totalReps;
  final double averageWeight;
  final double totalVolume;
  final double thisWeekVolume;
}

class _AllTimeSummaryGrid extends StatelessWidget {
  const _AllTimeSummaryGrid({required this.summary, required this.unit});

  final _HistorySummary summary;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final avgWeight = summary.averageWeight % 1 == 0
        ? '${summary.averageWeight.toInt()} $unit'
        : '${summary.averageWeight.toStringAsFixed(1)} $unit';
    final volumeLifted = _formatVolumeLifted(summary.totalVolume, unit);
    final cards = [
      ('Workouts', '${summary.totalWorkouts}', AppIcons.fitnessCenter),
      ('Reps', '${summary.totalReps}', AppIcons.checklist),
      ('Avg Weight', avgWeight, AppIcons.bolt),
      ('Volume', volumeLifted, AppIcons.localFireDepartment),
    ];

    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: i + 2 < cards.length ? 10 : 0),
            child: Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: cards[i].$1,
                    value: cards[i].$2,
                    icon: cards[i].$3,
                    accent: AppColors.yellow,
                    tone: i == 0 ? SurfaceTone.mint : SurfaceTone.violet,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatsCard(
                    title: cards[i + 1].$1,
                    value: cards[i + 1].$2,
                    icon: cards[i + 1].$3,
                    accent: AppColors.orange,
                    tone: i == 0 ? SurfaceTone.blue : SurfaceTone.coral,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WeeklySetCounterCard extends StatelessWidget {
  const _WeeklySetCounterCard({required this.items});

  final List<(String label, String? primary, String? secondary, int sets)> items;

  @override
  Widget build(BuildContext context) {
    final display = items.isEmpty
        ? _HistoryScreenState._muscleCatalog
            .take(6)
            .map((e) => (e.$1, e.$2, e.$3, 0))
            .toList()
        : items;

    final rows = <List<(String, String?, String?, int)>>[];
    for (var i = 0; i < display.length; i += 3) {
      rows.add(display.sublist(i, math.min(i + 3, display.length)));
    }

    return SurfaceCard(
      tone: SurfaceTone.violet,
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Set Counter',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final row in rows) ...[
            Row(
              children: [
                for (final item in row)
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 100,
                          child: Center(
                            child: MuscleGroupImageByString(
                              primary: item.$2,
                              secondary: item.$3,
                              fallbackLabel: item.$1,
                              size: _backLabels.contains(item.$1) ? 100 : 90,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$1,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${item.$4}',
                          style: const TextStyle(
                            color: AppColors.yellow,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _SegmentedPill(segmentCount: item.$4),
                      ],
                    ),
                  ),
                for (var i = row.length; i < 3; i++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

const _backLabels = {
  'Triceps',
  'Lats',
  'Trapezius',
  'Lower back',
  'Rhomboids',
  'Deltoids (back)',
};

class _SegmentedPill extends StatelessWidget {
  const _SegmentedPill({required this.segmentCount});

  final int segmentCount;

  @override
  Widget build(BuildContext context) {
    final segments = math.max(1, segmentCount);
    return SizedBox(
      width: 70,
      height: 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Row(
          children: [
            for (var i = 0; i < segments; i++) ...[
              if (i > 0) const SizedBox(width: 1),
              Expanded(
                child: ColoredBox(
                  color: segmentCount > 0 && i < segmentCount
                      ? AppColors.orange
                      : AppColors.gray.withValues(alpha: 0.45),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime? _parseHistoryDate(String raw) => DateTime.tryParse(raw);

bool _inRange(DateTime date, DateTime start, DateTime end) {
  return !date.isBefore(start) && !date.isAfter(end);
}

double _volumeInRange(
  List<HistoryEntry> history,
  DateTime start,
  DateTime end,
) {
  var sum = 0.0;
  for (final h in history) {
    final date = _parseHistoryDate(h.date);
    if (date == null || !_inRange(date, start, end)) continue;
    sum += h.totalVolume;
  }
  return sum;
}

int _setsInRange(
  List<HistoryEntry> history,
  DateTime start,
  DateTime end,
) {
  var count = 0;
  for (final h in history) {
    final date = _parseHistoryDate(h.date);
    if (date == null || !_inRange(date, start, end)) continue;
    for (final sets in h.exerciseSets.values) {
      count += sets.where((s) => s.isWorking).length;
    }
  }
  return count;
}

int _trainingDaysInRange(
  List<HistoryEntry> history,
  DateTime start,
  DateTime end,
) {
  final days = <String>{};
  for (final h in history) {
    final date = _parseHistoryDate(h.date);
    if (date == null || !_inRange(date, start, end)) continue;
    days.add(DateFormat('yyyy-MM-dd').format(date));
  }
  return days.length;
}

/// Counts working sets in [start]..[end] whose weight beat the prior max.
int _prsInRange(
  List<HistoryEntry> history,
  DateTime start,
  DateTime end,
) {
  final sorted = [...history]..sort((a, b) {
      final cmp = a.date.compareTo(b.date);
      if (cmp != 0) return cmp;
      return a.workoutId.compareTo(b.workoutId);
    });

  final best = <String, double>{};
  var prs = 0;
  for (final h in sorted) {
    final date = _parseHistoryDate(h.date);
    if (date == null) continue;
    final inWindow = _inRange(date, start, end);
    h.exerciseSets.forEach((exerciseId, sets) {
      for (final set in sets) {
        if (set.isWarmup || set.weight <= 0) continue;
        final prev = best[exerciseId] ?? 0;
        if (set.weight > prev) {
          if (inWindow && prev > 0) prs++;
          best[exerciseId] = set.weight;
        }
      }
    });
  }
  return prs;
}

List<DateTime> _monthDays(DateTime month) {
  final first = DateTime(month.year, month.month, 1);
  final length = DateUtils.getDaysInMonth(month.year, month.month);
  final startOffset = (first.weekday + 6) % 7; // Monday = 0
  final last = DateTime(month.year, month.month, length);
  final endOffset = 6 - ((last.weekday + 6) % 7);
  final prevMonth = DateTime(month.year, month.month - 1);
  final prevLength = DateUtils.getDaysInMonth(prevMonth.year, prevMonth.month);
  final nextMonth = DateTime(month.year, month.month + 1);

  final days = <DateTime>[];
  for (var offset = startOffset; offset >= 1; offset--) {
    days.add(DateTime(prevMonth.year, prevMonth.month, prevLength - offset + 1));
  }
  for (var day = 1; day <= length; day++) {
    days.add(DateTime(month.year, month.month, day));
  }
  for (var day = 1; day <= endOffset; day++) {
    days.add(DateTime(nextMonth.year, nextMonth.month, day));
  }
  return days;
}

Map<String, List<HistoryEntry>> _dateToWorkoutsMap(List<HistoryEntry> history) {
  final map = <String, List<HistoryEntry>>{};
  for (final h in history) {
    map.putIfAbsent(h.date, () => []).add(h);
  }
  for (final list in map.values) {
    list.sort((a, b) => a.workoutName.compareTo(b.workoutName));
  }
  return map;
}

_HistorySummary _buildSummary(AppRepository repo) {
  final history = repo.history;
  final weekAgo = DateTime.now().subtract(const Duration(days: 7));
  var volumeSum = 0.0;
  var weekVolume = 0.0;
  var repsSum = 0;
  var weightSum = 0.0;
  var weightCount = 0;

  for (final h in history) {
    volumeSum += h.totalVolume;
    repsSum += h.totalReps;
    if (h.totalReps > 0 && h.totalVolume > 0) {
      weightSum += h.totalVolume / h.totalReps;
      weightCount += 1;
    }
    final date = DateTime.tryParse(h.date);
    if (date != null && !date.isBefore(_dateOnly(weekAgo))) {
      weekVolume += h.totalVolume;
    }
  }

  return _HistorySummary(
    totalWorkouts: history.length,
    totalReps: repsSum,
    averageWeight: weightCount > 0 ? weightSum / weightCount : 0,
    totalVolume: volumeSum,
    thisWeekVolume: weekVolume,
  );
}

List<(String label, String? primary, String? secondary, int sets)> _topMuscleItems(
  AppRepository repo,
  DateTime weekAgo,
) {
  final exerciseMap = <String, Exercise>{
    for (final e in repo.exercises) e.id: e,
  };
  final counts = <String, int>{
    for (final m in _HistoryScreenState._muscleCatalog) m.$1: 0,
  };

  for (final h in repo.history) {
    final date = DateTime.tryParse(h.date);
    if (date == null || date.isBefore(_dateOnly(weekAgo))) continue;
    h.exerciseSets.forEach((exerciseId, sets) {
      final exercise = exerciseMap[exerciseId];
      if (exercise == null) return;
      final label = _muscleLabelFor(exercise);
      if (label == null) return;
      counts[label] =
          (counts[label] ?? 0) + sets.where((s) => s.isWorking).length;
    });
  }

  final ranked = _HistoryScreenState._muscleCatalog
      .map((m) => (m.$1, m.$2, m.$3, counts[m.$1] ?? 0))
      .toList()
    ..sort((a, b) => b.$4.compareTo(a.$4));
  return ranked.take(6).toList();
}

String? _muscleLabelFor(Exercise exercise) {
  final secondary = exercise.secondaryMuscleGroup?.trim().toLowerCase();
  final primary = exercise.muscleGroup?.trim().toLowerCase();
  for (final m in _HistoryScreenState._muscleCatalog) {
    final sec = m.$3?.toLowerCase();
    final pri = m.$2?.toLowerCase();
    if (sec != null && secondary == sec) return m.$1;
    if (pri != null && primary == pri) return m.$1;
  }
  final asset = MuscleAssets.forExercise(
    exercise.muscleGroup,
    exercise.secondaryMuscleGroup,
  );
  if (asset == null) return null;
  for (final m in _HistoryScreenState._muscleCatalog) {
    final mapped = MuscleAssets.forExercise(m.$2, m.$3);
    if (mapped == asset) return m.$1;
  }
  return null;
}

String _formatVolumeLifted(double totalVolume, String unit) {
  if (totalVolume >= 1000) {
    final thousands = (totalVolume / 1000 * 10).floorToDouble() / 10;
    return '${thousands.toStringAsFixed(1)}k $unit';
  }
  if (totalVolume % 1 == 0) return '${totalVolume.toInt()} $unit';
  return '${totalVolume.toStringAsFixed(1)} $unit';
}
