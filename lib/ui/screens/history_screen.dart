import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/history_entry.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/calendar_day_cell.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';
import '../components/scroll_if_overflow.dart';
import '../components/stats_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.contentOnly = false, this.initialMonth});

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

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    final seed = widget.initialMonth;
    _month = DateTime(seed?.year ?? n.year, seed?.month ?? n.month);
    final sameMonth =
        seed != null && seed.year == n.year && seed.month == n.month;
    _selectedDate = sameMonth || seed == null
        ? DateTime(n.year, n.month, n.day)
        : DateTime(_month.year, _month.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final summary = _buildSummary(repo);
    final dateToWorkouts = _dateToWorkoutsMap(repo.history);
    final workoutDateSet = {for (final d in repo.workoutDates) _dateOnly(d)};
    final selectedKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final selectedWorkouts =
        dateToWorkouts[selectedKey] ?? const <HistoryEntry>[];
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
              Text(
                DateFormat.MMMEd().format(_selectedDate),
                style: AppTypography.titleLarge.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 10),
              if (selectedWorkouts.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 22,
                    horizontal: 16,
                  ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
        for (
          var weekIndex = 0;
          weekIndex < weekDaysList.length;
          weekIndex++
        ) ...[
          if (weekIndex > 0) const SizedBox(height: _daySpacing),
          Builder(
            builder: (context) {
              final weekDays = weekDaysList[weekIndex];
              final hasWeekBadge = weekBadgeFlags[weekIndex];
              final hasPrev = weekIndex > 0 && weekBadgeFlags[weekIndex - 1];
              final hasNext =
                  weekIndex < weekBadgeFlags.length - 1 &&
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

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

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
    days.add(
      DateTime(prevMonth.year, prevMonth.month, prevLength - offset + 1),
    );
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

String _formatVolumeLifted(double totalVolume, String unit) {
  if (totalVolume >= 1000) {
    final thousands = (totalVolume / 1000 * 10).floorToDouble() / 10;
    return '${thousands.toStringAsFixed(1)}k $unit';
  }
  if (totalVolume % 1 == 0) return '${totalVolume.toInt()} $unit';
  return '${totalVolume.toStringAsFixed(1)} $unit';
}
