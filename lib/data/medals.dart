import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';

enum MedalTier { bronze, silver, gold, platinum }

extension MedalTierX on MedalTier {
  String get label => switch (this) {
        MedalTier.bronze => 'Bronze',
        MedalTier.silver => 'Silver',
        MedalTier.gold => 'Gold',
        MedalTier.platinum => 'Platinum',
      };

  MedalTierPalette get palette => switch (this) {
        MedalTier.bronze => const MedalTierPalette(
            metal: Color(0xFFB87333),
            metalLight: Color(0xFFE0A86A),
            metalDark: Color(0xFF7A4A22),
            ribbon: Color(0xFF8B4518),
            ink: Color(0xFF2A1608),
          ),
        MedalTier.silver => const MedalTierPalette(
            metal: Color(0xFFC0C7CE),
            metalLight: Color(0xFFE8EEF2),
            metalDark: Color(0xFF6E7882),
            ribbon: Color(0xFF5A6A78),
            ink: Color(0xFF1A2228),
          ),
        MedalTier.gold => const MedalTierPalette(
            metal: Color(0xFFD4A017),
            metalLight: Color(0xFFF0D060),
            metalDark: Color(0xFF8A6808),
            ribbon: Color(0xFFB8860B),
            ink: Color(0xFF2A1C00),
          ),
        MedalTier.platinum => const MedalTierPalette(
            metal: Color(0xFF40E0D0),
            metalLight: Color(0xFF9AF5EC),
            metalDark: Color(0xFF148A80),
            ribbon: Color(0xFF14B8A6),
            ink: Color(0xFF041412),
          ),
      };
}

class MedalTierPalette {
  const MedalTierPalette({
    required this.metal,
    required this.metalLight,
    required this.metalDark,
    required this.ribbon,
    required this.ink,
  });

  final Color metal;
  final Color metalLight;
  final Color metalDark;
  final Color ribbon;
  final Color ink;
}

Map<DateTime, int> workoutsByWeek(List<HistoryEntry> history) {
  final byWeek = <DateTime, int>{};
  for (final h in history) {
    final p = h.date.split('-');
    if (p.length != 3) continue;
    final d = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    final monday =
        d.subtract(Duration(days: (d.weekday - DateTime.monday) % 7));
    final key = DateTime(monday.year, monday.month, monday.day);
    byWeek[key] = (byWeek[key] ?? 0) + 1;
  }
  return byWeek;
}

class MedalDef {
  const MedalDef({
    required this.id,
    required this.title,
    required this.detail,
    required this.icon,
    required this.tier,
    required this.earned,
    required this.progress,
  });

  final String id;
  final String title;
  final String detail;
  final IconData icon;
  final MedalTier tier;
  final bool earned;
  final double progress;
}

int dailyStreak(List<HistoryEntry> history) {
  final days = <DateTime>{};
  for (final h in history) {
    final p = h.date.split('-');
    if (p.length != 3) continue;
    days.add(DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2])));
  }
  if (days.isEmpty) return 0;
  final today = DateTime.now();
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  var n = 0;
  while (days.contains(cursor)) {
    n++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return n;
}

int recordsBeaten(List<HistoryEntry> history) {
  final ordered = [...history]..sort((a, b) => a.date.compareTo(b.date));
  final best = <String, double>{};
  var n = 0;
  for (final h in ordered) {
    h.exerciseSets.forEach((id, sets) {
      var top = 0.0;
      for (final s in sets) {
        if (s.isWarmup) continue;
        if (s.weight > top) top = s.weight;
      }
      if (top <= 0) {
        if (h.topWeight > top) top = h.topWeight;
      }
      if (top <= 0) return;
      final before = best[id];
      if (before != null && top > before) n++;
      if (before == null || top > before) best[id] = top;
    });
  }
  return n;
}

/// Onyx FIT medals — only what the app actually tracks.
List<MedalDef> evaluateMedals({
  required List<HistoryEntry> history,
  required int routineCount,
  required bool onboarded,
  required String weightUnit,
  required int weeklyStreak,
  required int automationCount,
  required int exerciseLibraryCount,
}) {
  final sessions = history.length;
  final dayStreak = dailyStreak(history);
  final volume = history.fold<double>(0, (a, h) => a + h.totalVolume);
  final sets = history.fold<int>(
    0,
    (a, h) =>
        a +
        h.exerciseSets.values.fold<int>(
          0,
          (b, s) => b + s.where((x) => x.isWorking).length,
        ),
  );
  final totalReps = history.fold<int>(0, (a, h) => a + h.totalReps);
  final hours = history.fold<int>(0, (a, h) => a + h.elapsedSeconds) ~/ 3600;
  final heaviest = history.fold<double>(
    0,
    (a, h) => h.totalVolume > a ? h.totalVolume : a,
  );
  final longestMin = history.fold<int>(
        0,
        (a, h) => h.elapsedSeconds > a ? h.elapsedSeconds : a,
      ) ~/
      60;
  final trainedExercises = <String>{
    for (final h in history) ...h.exerciseSets.keys,
  }.length;
  final records = recordsBeaten(history);
  final byWeek = workoutsByWeek(history);
  final weekBadges = byWeek.values.where((c) => c >= 3).length;
  final perfectWeeks = byWeek.values.where((c) => c >= 5).length;
  final doubleDays = () {
    final byDay = <String, int>{};
    for (final h in history) {
      byDay[h.date] = (byDay[h.date] ?? 0) + 1;
    }
    return byDay.values.where((c) => c >= 2).length;
  }();
  final last30 = () {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    var n = 0;
    for (final h in history) {
      final p = h.date.split('-');
      if (p.length != 3) continue;
      final d = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
      if (!d.isBefore(cutoff)) n++;
    }
    return n;
  }();

  MedalDef m({
    required String id,
    required String title,
    required String detail,
    required IconData icon,
    required MedalTier tier,
    required int value,
    required int goal,
  }) {
    final earned = value >= goal;
    return MedalDef(
      id: id,
      title: title,
      detail: detail,
      icon: icon,
      tier: tier,
      earned: earned,
      progress: goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0),
    );
  }

  final unit = weightUnit == 'lbs' ? 'lbs' : 'kg';
  final list = <MedalDef>[
    m(
      id: 'firstStep',
      title: 'First step',
      detail: 'Set up your profile and enter Onyx FIT.',
      icon: Icons.flag_outlined,
      tier: MedalTier.bronze,
      value: onboarded || sessions > 0 ? 1 : 0,
      goal: 1,
    ),
    m(
      id: 'firstWorkout',
      title: 'First workout',
      detail: 'Log your first completed session.',
      icon: Icons.fitness_center_outlined,
      tier: MedalTier.bronze,
      value: sessions,
      goal: 1,
    ),
    m(
      id: 'firstRoutine',
      title: 'First routine',
      detail: 'Save a workout plan you can reuse.',
      icon: Icons.list_alt_outlined,
      tier: MedalTier.bronze,
      value: routineCount,
      goal: 1,
    ),
    m(
      id: 'firstRecord',
      title: 'First record',
      detail: 'Beat your best weight on any exercise.',
      icon: Icons.emoji_events_outlined,
      tier: MedalTier.bronze,
      value: records,
      goal: 1,
    ),
    m(
      id: 'firstLogic',
      title: 'Logic spark',
      detail: 'Create your first Workout Logic rule.',
      icon: Icons.settings_suggest_outlined,
      tier: MedalTier.bronze,
      value: automationCount,
      goal: 1,
    ),
    m(
      id: 'workouts10',
      title: 'Ten workouts',
      detail: 'Complete 10 sessions.',
      icon: Icons.looks_one_outlined,
      tier: MedalTier.bronze,
      value: sessions,
      goal: 10,
    ),
    m(
      id: 'workouts25',
      title: 'Quarter century',
      detail: 'Complete 25 sessions.',
      icon: Icons.looks_two_outlined,
      tier: MedalTier.silver,
      value: sessions,
      goal: 25,
    ),
    m(
      id: 'workouts50',
      title: 'Fifty workouts',
      detail: 'Complete 50 sessions.',
      icon: Icons.sports_gymnastics_outlined,
      tier: MedalTier.silver,
      value: sessions,
      goal: 50,
    ),
    m(
      id: 'workouts100',
      title: 'Century club',
      detail: 'Complete 100 sessions.',
      icon: Icons.military_tech_outlined,
      tier: MedalTier.gold,
      value: sessions,
      goal: 100,
    ),
    m(
      id: 'workouts250',
      title: 'Iron calendar',
      detail: 'Complete 250 sessions.',
      icon: Icons.workspace_premium_outlined,
      tier: MedalTier.platinum,
      value: sessions,
      goal: 250,
    ),
    m(
      id: 'weekBadge1',
      title: 'Week badge',
      detail: 'Hit 3+ workouts in a single week.',
      icon: Icons.shield_outlined,
      tier: MedalTier.bronze,
      value: weekBadges,
      goal: 1,
    ),
    m(
      id: 'weekBadge4',
      title: 'Badge hunter',
      detail: 'Earn 4 week badges (3+ sessions).',
      icon: Icons.verified_outlined,
      tier: MedalTier.silver,
      value: weekBadges,
      goal: 4,
    ),
    m(
      id: 'weekBadge12',
      title: 'Seasoned',
      detail: 'Earn 12 week badges.',
      icon: Icons.workspace_premium,
      tier: MedalTier.gold,
      value: weekBadges,
      goal: 12,
    ),
    m(
      id: 'weeklyStreak1',
      title: 'Week warrior',
      detail: 'Hold a 1-week streak (3+ sessions).',
      icon: Icons.local_fire_department_outlined,
      tier: MedalTier.bronze,
      value: weeklyStreak,
      goal: 1,
    ),
    m(
      id: 'weeklyStreak4',
      title: 'On fire',
      detail: 'Hold a 4-week streak.',
      icon: Icons.whatshot_outlined,
      tier: MedalTier.silver,
      value: weeklyStreak,
      goal: 4,
    ),
    m(
      id: 'weeklyStreak8',
      title: 'Unbreakable',
      detail: 'Hold an 8-week streak.',
      icon: Icons.bolt_outlined,
      tier: MedalTier.gold,
      value: weeklyStreak,
      goal: 8,
    ),
    m(
      id: 'perfectWeek',
      title: 'Perfect week',
      detail: 'Train 5+ times in one week.',
      icon: Icons.star_outline,
      tier: MedalTier.silver,
      value: perfectWeeks,
      goal: 1,
    ),
    m(
      id: 'doubleDay',
      title: 'Double day',
      detail: 'Log 2 workouts on the same day.',
      icon: Icons.sync_alt_outlined,
      tier: MedalTier.bronze,
      value: doubleDays,
      goal: 1,
    ),
    m(
      id: 'dayStreak3',
      title: 'Three in a row',
      detail: 'Train three days straight.',
      icon: Icons.calendar_view_day_outlined,
      tier: MedalTier.bronze,
      value: dayStreak,
      goal: 3,
    ),
    m(
      id: 'dayStreak7',
      title: 'Seven days',
      detail: 'Train seven days straight.',
      icon: Icons.calendar_month_outlined,
      tier: MedalTier.silver,
      value: dayStreak,
      goal: 7,
    ),
    m(
      id: 'monthActive',
      title: 'Active month',
      detail: 'Complete 8 workouts in the last 30 days.',
      icon: Icons.event_available_outlined,
      tier: MedalTier.silver,
      value: last30,
      goal: 8,
    ),
    m(
      id: 'monthBeast',
      title: 'Month beast',
      detail: 'Complete 16 workouts in the last 30 days.',
      icon: Icons.event_repeat_outlined,
      tier: MedalTier.gold,
      value: last30,
      goal: 16,
    ),
    m(
      id: 'tonne1',
      title: 'One tonne',
      detail: 'Lift 1,000 $unit total volume.',
      icon: Icons.scale_outlined,
      tier: MedalTier.bronze,
      value: volume.round(),
      goal: 1000,
    ),
    m(
      id: 'tonnes10',
      title: 'Ten tonnes',
      detail: 'Lift 10,000 $unit total volume.',
      icon: Icons.fitness_center,
      tier: MedalTier.silver,
      value: volume.round(),
      goal: 10000,
    ),
    m(
      id: 'tonnes50',
      title: 'Fifty tonnes',
      detail: 'Lift 50,000 $unit total volume.',
      icon: Icons.landscape_outlined,
      tier: MedalTier.gold,
      value: volume.round(),
      goal: 50000,
    ),
    m(
      id: 'tonnes100',
      title: 'Hundred tonnes',
      detail: 'Lift 100,000 $unit total volume.',
      icon: Icons.diamond_outlined,
      tier: MedalTier.platinum,
      value: volume.round(),
      goal: 100000,
    ),
    m(
      id: 'heavyDay',
      title: 'Heavy day',
      detail: 'Move 10,000 $unit in a single session.',
      icon: Icons.trending_up_outlined,
      tier: MedalTier.gold,
      value: heaviest.round(),
      goal: 10000,
    ),
    m(
      id: 'sets100',
      title: 'Hundred sets',
      detail: 'Finish 100 sets.',
      icon: Icons.replay_outlined,
      tier: MedalTier.bronze,
      value: sets,
      goal: 100,
    ),
    m(
      id: 'sets500',
      title: 'Five hundred sets',
      detail: 'Finish 500 sets.',
      icon: Icons.layers_outlined,
      tier: MedalTier.silver,
      value: sets,
      goal: 500,
    ),
    m(
      id: 'sets2000',
      title: 'Two thousand sets',
      detail: 'Finish 2,000 sets.',
      icon: Icons.grid_view_outlined,
      tier: MedalTier.gold,
      value: sets,
      goal: 2000,
    ),
    m(
      id: 'reps1000',
      title: 'Rep machine',
      detail: 'Log 1,000 total reps.',
      icon: Icons.repeat_outlined,
      tier: MedalTier.bronze,
      value: totalReps,
      goal: 1000,
    ),
    m(
      id: 'reps10000',
      title: 'Rep factory',
      detail: 'Log 10,000 total reps.',
      icon: Icons.all_inclusive_outlined,
      tier: MedalTier.gold,
      value: totalReps,
      goal: 10000,
    ),
    m(
      id: 'hours10',
      title: 'Ten hours',
      detail: 'Train for 10 hours total.',
      icon: Icons.schedule_outlined,
      tier: MedalTier.bronze,
      value: hours,
      goal: 10,
    ),
    m(
      id: 'hours50',
      title: 'Fifty hours',
      detail: 'Train for 50 hours total.',
      icon: Icons.hourglass_bottom_outlined,
      tier: MedalTier.gold,
      value: hours,
      goal: 50,
    ),
    m(
      id: 'longSession',
      title: 'Long session',
      detail: 'Finish a workout of 60+ minutes.',
      icon: Icons.timer_outlined,
      tier: MedalTier.silver,
      value: longestMin,
      goal: 60,
    ),
    m(
      id: 'marathonSession',
      title: 'Marathon session',
      detail: 'Finish a workout of 90+ minutes.',
      icon: Icons.av_timer_outlined,
      tier: MedalTier.gold,
      value: longestMin,
      goal: 90,
    ),
    m(
      id: 'library20',
      title: 'Library starter',
      detail: 'Have 20 exercises in your library.',
      icon: Icons.menu_book_outlined,
      tier: MedalTier.bronze,
      value: exerciseLibraryCount,
      goal: 20,
    ),
    m(
      id: 'library50',
      title: 'Full shelf',
      detail: 'Have 50 exercises in your library.',
      icon: Icons.auto_stories_outlined,
      tier: MedalTier.silver,
      value: exerciseLibraryCount,
      goal: 50,
    ),
    m(
      id: 'explorer15',
      title: 'Explorer',
      detail: 'Train 15 different exercises.',
      icon: Icons.explore_outlined,
      tier: MedalTier.bronze,
      value: trainedExercises,
      goal: 15,
    ),
    m(
      id: 'explorer40',
      title: 'Variety pack',
      detail: 'Train 40 different exercises.',
      icon: Icons.travel_explore_outlined,
      tier: MedalTier.silver,
      value: trainedExercises,
      goal: 40,
    ),
    m(
      id: 'splitReady',
      title: 'Split ready',
      detail: 'Save 4 workout routines.',
      icon: Icons.view_week_outlined,
      tier: MedalTier.silver,
      value: routineCount,
      goal: 4,
    ),
    m(
      id: 'logicPack',
      title: 'Logic pack',
      detail: 'Create 3 Workout Logic rules.',
      icon: Icons.tune_outlined,
      tier: MedalTier.silver,
      value: automationCount,
      goal: 3,
    ),
    m(
      id: 'records10',
      title: 'Record chase',
      detail: 'Break 10 personal records.',
      icon: Icons.military_tech,
      tier: MedalTier.silver,
      value: records,
      goal: 10,
    ),
    m(
      id: 'records50',
      title: 'Record hunter',
      detail: 'Break 50 personal records.',
      icon: Icons.auto_awesome_outlined,
      tier: MedalTier.platinum,
      value: records,
      goal: 50,
    ),
  ];

  final earned = list.where((e) => e.earned).toList();
  final locked = list.where((e) => !e.earned).toList();
  return [...earned, ...locked];
}
