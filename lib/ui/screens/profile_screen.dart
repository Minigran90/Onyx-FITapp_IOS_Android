import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../data/medals.dart';
import '../../models/history_entry.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';
import '../components/medal_badge.dart';
import '../components/scroll_if_overflow.dart';

/// Mirrors Android `ProfileScreen.kt` (no FITpin / Firebase).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final name = (repo.userName?.trim().isNotEmpty == true)
        ? repo.userName!.trim()
        : 'User';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final streak = _calculateWeeklyStreak(repo.history);

    final body = ListView(
      physics: const ScrollIfOverflowPhysics(),
      padding: EdgeInsets.fromLTRB(16, 0, 16, widget.contentOnly ? 140 : 16),
      children: [
        if (widget.contentOnly) const StatusBarScrollInset(),
        if (widget.contentOnly)
          ScreenHeader(
            title: 'Profile',
            trailing: IconButton(
              onPressed: () => _openEditSheet(context, repo),
              icon: const Icon(AppIcons.edit, color: AppColors.yellow),
              tooltip: 'Edit',
            ),
          )
        else
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(AppIcons.arrowBack, color: AppColors.white),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _openEditSheet(context, repo),
                icon: const Icon(AppIcons.edit, color: AppColors.yellow),
              ),
            ],
          ),
        const SizedBox(height: 6),
        Column(
          children: [
            _AvatarPlaceholder(
              initial: initial,
              onPickPhoto: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Photo picker is a placeholder.'),
                    backgroundColor: AppColors.surface,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: AppTypography.headlineLarge.copyWith(fontSize: 28),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (repo.fitnessGoal?.isNotEmpty == true)
                  _BadgePill(
                    text: repo.fitnessGoal!,
                    borderColor: AppColors.yellow,
                  ),
                if (repo.fitnessGoal?.isNotEmpty == true &&
                    repo.experienceLevel?.isNotEmpty == true)
                  const SizedBox(width: 10),
                if (repo.experienceLevel?.isNotEmpty == true)
                  _BadgePill(text: repo.experienceLevel!),
              ],
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: _BodyStatCard(
                title: 'Weight',
                value: repo.weight != null
                    ? repo.weight!.toStringAsFixed(1)
                    : '-',
                unit: repo.weightUnit,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BodyStatCard(
                title: 'Height',
                value: repo.height != null
                    ? repo.height!.toStringAsFixed(0)
                    : '-',
                unit: 'cm',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BodyStatCard(
                title: 'Age',
                value: repo.age?.toString() ?? '-',
                unit: 'y',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _MedalsSection(
          medals: evaluateMedals(
            history: repo.history,
            routineCount: repo.workouts.length,
            onboarded:
                repo.isSetupCompleted ||
                (repo.userName?.trim().isNotEmpty == true),
            weightUnit: repo.weightUnit,
            weeklyStreak: streak,
            automationCount: repo.automations.length,
            exerciseLibraryCount: repo.exercises.length,
          ),
        ),
        const SizedBox(height: 22),
        _HistoryYearSection(
          history: repo.history,
          weightUnit: repo.weightUnit,
          onOpenMonth: (month) {
            final q = '${month.year}-${month.month.toString().padLeft(2, '0')}';
            context.push('/history_screen?month=$q');
          },
        ),
        const SizedBox(height: 28),
      ],
    );

    if (widget.contentOnly) return body;
    return GradientScaffold(body: body);
  }

  Future<void> _openEditSheet(BuildContext context, AppRepository repo) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.black.withValues(alpha: 0.82),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => _EditProfileSheet(
        initialName: repo.userName ?? '',
        initialWeight: repo.weight?.toString() ?? '',
        initialHeight: repo.height?.toString() ?? '',
        initialAge: repo.age?.toString() ?? '',
        initialUnit: repo.weightUnit,
        onSave: (name, weight, height, age, unit) async {
          await repo.saveProfile(
            name: name,
            weight: double.tryParse(weight),
            height: double.tryParse(height),
            age: int.tryParse(age),
            unit: unit,
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.initial, required this.onPickPhoto});

  final String initial;
  final VoidCallback onPickPhoto;

  @override
  Widget build(BuildContext context) {
    const size = 110.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface.withValues(alpha: 0.9),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.2),
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              initial.toUpperCase(),
              style: AppTypography.headlineLarge.copyWith(fontSize: size / 3),
            ),
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Material(
              color: AppColors.yellow,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPickPhoto,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    AppIcons.cameraAlt,
                    color: AppColors.black,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyStatCard extends StatelessWidget {
  const _BodyStatCard({
    required this.title,
    required this.value,
    required this.unit,
  });

  final String title;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final tone = switch (title) {
      'Weight' => SurfaceTone.mint,
      'Height' => SurfaceTone.blue,
      _ => SurfaceTone.violet,
    };
    return SurfaceCard(
      tone: tone,
      borderRadius: 14,
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.gray,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: AppTypography.bodyMedium.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.text, this.borderColor});

  final String text;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: borderColor ?? AppColors.outline),
      ),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.white),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialName,
    required this.initialWeight,
    required this.initialHeight,
    required this.initialAge,
    required this.initialUnit,
    required this.onSave,
  });

  final String initialName;
  final String initialWeight;
  final String initialHeight;
  final String initialAge;
  final String initialUnit;
  final Future<void> Function(
    String name,
    String weight,
    String height,
    String age,
    String unit,
  )
  onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name;
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _age;
  late String _unit;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _weight = TextEditingController(text: widget.initialWeight);
    _height = TextEditingController(text: widget.initialHeight);
    _age = TextEditingController(text: widget.initialAge);
    _unit = widget.initialUnit;
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(26, 8, 26, 14 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.gray.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Edit Profile',
              style: AppTypography.headlineLarge.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 12),
            Text(
              'Personal',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 6),
            _EditField(label: 'Username', controller: _name),
            const SizedBox(height: 12),
            Text(
              'Body metrics and units',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _EditField(
                    label: 'Weight',
                    controller: _weight,
                    unit: _unit,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _EditField(
                    label: 'Height',
                    controller: _height,
                    unit: 'cm',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _EditField(
                    label: 'Age',
                    controller: _age,
                    unit: 'y',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Units',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _UnitHalf(
                                label: 'kg',
                                selected: _unit == 'kg',
                                left: true,
                                onTap: () => setState(() => _unit = 'kg'),
                              ),
                            ),
                            Container(
                              width: 1,
                              color: AppColors.white.withValues(alpha: 0.1),
                            ),
                            Expanded(
                              child: _UnitHalf(
                                label: 'lbs',
                                selected: _unit == 'lbs',
                                left: false,
                                onTap: () => setState(() => _unit = 'lbs'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            BigActionButton(
              text: _saving ? 'Saving...' : 'Save changes',
              enabled: !_saving,
              textSize: 18,
              onPressed: () async {
                if (_saving) return;
                setState(() => _saving = true);
                await widget.onSave(
                  _name.text.trim(),
                  _weight.text.trim(),
                  _height.text.trim(),
                  _age.text.trim(),
                  _unit,
                );
                if (mounted) setState(() => _saving = false);
              },
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.label,
    required this.controller,
    this.unit,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String? unit;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: AppTypography.bodyLarge,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Enter $label',
                    hintStyle: AppTypography.bodyMedium,
                  ),
                ),
              ),
              if (unit != null)
                Text(
                  unit!,
                  style: AppTypography.bodyMedium.copyWith(fontSize: 14),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnitHalf extends StatelessWidget {
  const _UnitHalf({
    required this.label,
    required this.selected,
    required this.left,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.yellow : const Color(0x00000000),
      borderRadius: BorderRadius.horizontal(
        left: left ? const Radius.circular(14) : Radius.zero,
        right: left ? Radius.zero : const Radius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.horizontal(
          left: left ? const Radius.circular(14) : Radius.zero,
          right: left ? Radius.zero : const Radius.circular(14),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.black : AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

int _calculateWeeklyStreak(List<HistoryEntry> history) {
  const parts = 3;
  final byWeek = workoutsByWeek(history);
  final now = DateTime.now();
  var week = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: (now.weekday - DateTime.monday) % 7));
  int countFor(DateTime w) => byWeek[DateTime(w.year, w.month, w.day)] ?? 0;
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
  return streak.clamp(0, 999);
}

class _MedalsSection extends StatelessWidget {
  const _MedalsSection({required this.medals});

  final List<MedalDef> medals;

  @override
  Widget build(BuildContext context) {
    final earned = medals.where((m) => m.earned).length;
    return _ProfileShelfBox(
      title: 'Medals',
      count: '$earned / ${medals.length}',
      onTapTitle: () => context.push('/medals_screen'),
      child: SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: medals.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final m = medals[i];
            return _MedalTile(
              medal: m,
              onTap: () {
                final pct = (m.progress * 100).round();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      m.earned
                          ? '${m.title} · ${m.tier.label} — ${m.detail}'
                          : '${m.title} · ${m.tier.label} · $pct% — ${m.detail}',
                    ),
                    backgroundColor: AppColors.surface,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MedalTile extends StatelessWidget {
  const _MedalTile({required this.medal, required this.onTap});

  final MedalDef medal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final earned = medal.earned;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            MedalBadge(medal: medal, size: 54),
            const SizedBox(height: 6),
            Text(
              medal.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 10,
                height: 1.1,
                color: earned ? AppColors.white : AppColors.gray,
                fontWeight: earned ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _monthInitials = [
  'J',
  'F',
  'M',
  'A',
  'M',
  'J',
  'J',
  'A',
  'S',
  'O',
  'N',
  'D',
];
const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

(List<int>, double) _yearHistoryStats(List<HistoryEntry> history) {
  final year = DateTime.now().year;
  final months = List<int>.filled(12, 0);
  var volume = 0.0;
  for (final h in history) {
    final p = h.date.split('-');
    if (p.length != 3) continue;
    final y = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    if (y != year || m == null || m < 1 || m > 12) continue;
    months[m - 1]++;
    volume += h.totalVolume;
  }
  return (months, volume);
}

(String, String) _liftedSpan(double amount, String unit) {
  if (amount < 1000) return (amount.round().toString(), unit);
  final k = amount / 1000;
  final value = k >= 10 ? k.round().toString() : k.toStringAsFixed(1);
  return (value, unit == 'kg' ? 't' : 'k $unit');
}

class _HistoryYearSection extends StatelessWidget {
  const _HistoryYearSection({
    required this.history,
    required this.weightUnit,
    required this.onOpenMonth,
  });

  final List<HistoryEntry> history;
  final String weightUnit;
  final void Function(DateTime month) onOpenMonth;

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final (months, volume) = _yearHistoryStats(history);
    final peak = months.fold<int>(1, math.max);
    final thisMonth = DateTime.now().month;
    final sessionsThisYear = months.fold<int>(0, (a, b) => a + b);
    final monthsTrained = months.where((n) => n > 0).length;
    final lifted = _liftedSpan(volume, weightUnit);
    var best = 0;
    for (var i = 1; i < 12; i++) {
      if (months[i] > months[best]) best = i;
    }
    final bestMonth = months[best] == 0 ? 0 : best + 1;

    return SurfaceCard(
      tone: SurfaceTone.blue,
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'History',
                style: AppTypography.titleLarge.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$year',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.gray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _YearStat(
                  value: '$sessionsThisYear',
                  unit: '',
                  label: 'Workouts',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _YearStat(
                  value: lifted.$1,
                  unit: lifted.$2,
                  label: 'Lifted',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _YearStat(
                  value: '$monthsTrained',
                  unit: '/12',
                  label: 'Months',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 92,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var m = 1; m <= 12; m++) ...[
                  if (m > 1) const SizedBox(width: 4),
                  Expanded(
                    child: _MonthBar(
                      label: _monthInitials[m - 1],
                      count: months[m - 1],
                      peak: peak,
                      current: m == thisMonth,
                      onTap: months[m - 1] > 0
                          ? () => onOpenMonth(DateTime(year, m))
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (bestMonth > 0) ...[
            const SizedBox(height: 14),
            Text(
              'Best month · ${_monthNames[bestMonth - 1]} · ${months[bestMonth - 1]}',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12,
                color: AppColors.gray,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _YearStat extends StatelessWidget {
  const _YearStat({
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: AppTypography.headlineLarge.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 3),
                  Text(
                    unit,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.label,
    required this.count,
    required this.peak,
    required this.current,
    required this.onTap,
  });

  final String label;
  final int count;
  final int peak;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = peak <= 0 ? 0.0 : count / peak;
    final barColor = current
        ? AppColors.yellow
        : (count > 0 ? AppColors.blue : AppColors.surfaceHigh);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) {
                  return Container(
                    width: double.infinity,
                    height: 8 + 58 * v,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: current ? AppColors.white : AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}

/// FitMane-style shelf: content first, title + count below.
class _ProfileShelfBox extends StatelessWidget {
  const _ProfileShelfBox({
    required this.title,
    required this.child,
    this.count,
    this.onTapTitle,
  });

  final String title;
  final String? count;
  final VoidCallback? onTapTitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: SurfaceTone.blue,
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          const SizedBox(height: 12),
          InkWell(
            onTap: onTapTitle,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Text(
                  title,
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    count!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.gray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
