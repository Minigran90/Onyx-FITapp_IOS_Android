import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/medals.dart';
import '../../theme/app_colors.dart';

/// Metallic disc medal, colored by [MedalTier].
class MedalBadge extends StatelessWidget {
  const MedalBadge({
    super.key,
    required this.medal,
    this.size = 56,
    this.showProgress = true,
  });

  final MedalDef medal;
  final double size;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final earned = medal.earned;
    final palette = medal.tier.palette;
    final metal = earned ? palette.metal : const Color(0xFF4A5C62);
    final metalDark = earned ? palette.metalDark : const Color(0xFF2A363A);
    final metalLight = earned ? palette.metalLight : const Color(0xFF6A7E84);
    final iconColor =
        earned ? palette.ink : AppColors.gray.withValues(alpha: 0.55);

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
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.4),
                radius: 0.95,
                colors: earned
                    ? [metalLight, metal, metalDark]
                    : [
                        metalLight.withValues(alpha: 0.45),
                        metal,
                        metalDark,
                      ],
              ),
              boxShadow: earned
                  ? [
                      BoxShadow(
                        color: metal.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
              border: Border.all(
                color: metalLight.withValues(alpha: earned ? 0.95 : 0.3),
                width: math.max(1.6, size * 0.04),
              ),
            ),
          ),
          Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: earned
                    ? [
                        metalDark.withValues(alpha: 0.4),
                        metal.withValues(alpha: 0.12),
                        metalLight.withValues(alpha: 0.45),
                      ]
                    : [
                        Colors.black.withValues(alpha: 0.4),
                        metalDark.withValues(alpha: 0.18),
                      ],
              ),
              border: Border.all(
                color: metalLight.withValues(alpha: earned ? 0.55 : 0.18),
                width: 1,
              ),
            ),
            child: Icon(
              medal.icon,
              size: size * 0.34,
              color: iconColor,
            ),
          ),
          if (!earned && showProgress)
            SizedBox(
              width: size * 0.92,
              height: size * 0.92,
              child: CircularProgressIndicator(
                value: medal.progress,
                strokeWidth: math.max(1.8, size * 0.045),
                backgroundColor: Colors.black.withValues(alpha: 0.28),
                color: metalLight.withValues(alpha: 0.8),
              ),
            ),
        ],
      ),
    );
  }
}
