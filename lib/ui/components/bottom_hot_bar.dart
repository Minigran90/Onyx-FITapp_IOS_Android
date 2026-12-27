import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';

/// Floating capsule bottom navigation — icons only.
class BottomHotBar extends StatelessWidget {
  const BottomHotBar({
    super.key,
    required this.active,
    required this.onHome,
    required this.onWorkouts,
    required this.onHistory,
    required this.onProfile,
  });

  final String active;
  final VoidCallback onHome;
  final VoidCallback onWorkouts;
  final VoidCallback onHistory;
  final VoidCallback onProfile;

  /// Previous size 32/72; shrunk by 1/4 → 75%.
  static const double _iconSize = 24;
  static const double _slotWidth = 54;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.capsuleGradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outlineMint),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withValues(alpha: 0.18),
                blurRadius: 21,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.45),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _item(
                  selected: active == 'home',
                  onTap: onHome,
                  customHome: true,
                ),
                _item(
                  selected: active == 'workouts',
                  onTap: onWorkouts,
                  icon: AppIcons.workouts,
                ),
                _item(
                  selected: active == 'history',
                  onTap: onHistory,
                  icon: AppIcons.history,
                ),
                _item(
                  selected: active == 'profile',
                  onTap: onProfile,
                  icon: AppIcons.person,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item({
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    bool customHome = false,
  }) {
    final color = selected ? AppColors.yellow : AppColors.gray;
    return SizedBox(
      width: _slotWidth,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        splashColor: const Color(0x00000000),
        highlightColor: AppColors.yellow.withValues(alpha: 0.08),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.yellow.withValues(alpha: 0.14)
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(17),
          ),
          child: SizedBox(
            height: _iconSize,
            width: _iconSize,
            child: Center(
              child: customHome
                  ? CustomPaint(
                      size: const Size(_iconSize, _iconSize),
                      painter: _HomeIconPainter(
                        color: color,
                        cutout: AppColors.surfaceHigh,
                      ),
                    )
                  : Icon(icon, color: color, size: _iconSize),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeIconPainter extends CustomPainter {
  _HomeIconPainter({required this.color, required this.cutout});

  final Color color;
  final Color cutout;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final house = Path()
      ..moveTo(12 * scale, 3 * scale)
      ..lineTo(4 * scale, 9 * scale)
      ..lineTo(4 * scale, 20 * scale)
      ..lineTo(5 * scale, 21 * scale)
      ..lineTo(9 * scale, 21 * scale)
      ..lineTo(10 * scale, 20 * scale)
      ..lineTo(10 * scale, 14 * scale)
      ..lineTo(11 * scale, 13 * scale)
      ..lineTo(13 * scale, 13 * scale)
      ..lineTo(14 * scale, 14 * scale)
      ..lineTo(14 * scale, 20 * scale)
      ..lineTo(15 * scale, 21 * scale)
      ..lineTo(19 * scale, 21 * scale)
      ..lineTo(20 * scale, 20 * scale)
      ..lineTo(20 * scale, 9 * scale)
      ..close();
    final door = Path()
      ..moveTo(10.5 * scale, 21 * scale)
      ..lineTo(10.5 * scale, 15 * scale)
      ..lineTo(13.5 * scale, 15 * scale)
      ..lineTo(13.5 * scale, 21 * scale)
      ..close();
    canvas.drawPath(house, Paint()..color = color);
    canvas.drawPath(door, Paint()..color = cutout);
  }

  @override
  bool shouldRepaint(covariant _HomeIconPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cutout != cutout;
}
