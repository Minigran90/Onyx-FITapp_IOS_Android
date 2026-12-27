import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import 'gradient_scaffold.dart';

/// Compact stat tile — mirrors Android `StatsCard` / `WorkoutStatsCard` feel.
class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.accent = AppColors.yellow,
    this.tone = SurfaceTone.neutral,
    this.onTap,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color accent;
  final SurfaceTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: tone,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.gray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.headlineLarge.copyWith(color: accent)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppTypography.bodyMedium),
          ],
        ],
      ),
    );
  }
}
