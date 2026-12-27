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
import '../components/medal_badge.dart';

class MedalsScreen extends StatelessWidget {
  const MedalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final streak = _weeklyStreak(repo.history);
    final medals = evaluateMedals(
      history: repo.history,
      routineCount: repo.workouts.length,
      onboarded: repo.isSetupCompleted ||
          (repo.userName?.trim().isNotEmpty == true),
      weightUnit: repo.weightUnit,
      weeklyStreak: streak,
      automationCount: repo.automations.length,
      exerciseLibraryCount: repo.exercises.length,
    );
    final earned = medals.where((m) => m.earned).toList();
    final locked = medals.where((m) => !m.earned).toList();

    return GradientScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(AppIcons.arrowBack, color: AppColors.white),
              ),
              Expanded(
                child: Text(
                  'Medals',
                  style: AppTypography.headlineLarge.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${earned.length} / ${medals.length} earned',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(color: AppColors.gray),
          ),
          if (earned.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(
              'Earned',
              style: AppTypography.titleLarge.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...earned.map((m) => _MedalCard(medal: m)),
          ],
          if (locked.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(
              'Locked',
              style: AppTypography.titleLarge.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...locked.map((m) => _MedalCard(medal: m)),
          ],
        ],
      ),
    );
  }
}

class _MedalCard extends StatelessWidget {
  const _MedalCard({required this.medal});

  final MedalDef medal;

  @override
  Widget build(BuildContext context) {
    final earned = medal.earned;
    final pct = (medal.progress * 100).round().clamp(0, 100);
    final palette = medal.tier.palette;
    final metal = earned ? palette.metal : AppColors.gray;
    final metalLight = earned ? palette.metalLight : AppColors.gray;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: earned
                ? [
                    Color.lerp(AppColors.surfaceElevated, metal, 0.18)!,
                    AppColors.surface,
                  ]
                : [
                    AppColors.surfaceElevated,
                    AppColors.surface,
                  ],
          ),
          border: Border.all(
            color: metal.withValues(alpha: earned ? 0.55 : 0.22),
            width: earned ? 1.2 : 1,
          ),
          boxShadow: earned
              ? [
                  BoxShadow(
                    color: metal.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MedalBadge(medal: medal, size: 58, showProgress: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medal.title,
                        style: AppTypography.titleLarge.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: earned ? AppColors.white : AppColors.gray,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: metal.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: metal.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          medal.tier.label.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: earned ? metalLight : AppColors.gray,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      earned ? 'Done' : '$pct%',
                      style: AppTypography.titleLarge.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: earned ? metalLight : AppColors.gray,
                      ),
                    ),
                    if (!earned)
                      Text(
                        'locked',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 11,
                          color: AppColors.gray.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              medal.detail,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.gray,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: medal.progress.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: Colors.black.withValues(alpha: 0.28),
                color: metal.withValues(alpha: earned ? 0.95 : 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

int _weeklyStreak(List<HistoryEntry> history) {
  const parts = 3;
  final byWeek = workoutsByWeek(history);
  final now = DateTime.now();
  var week = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: (now.weekday - DateTime.monday) % 7));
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
  return streak.clamp(0, 999);
}
