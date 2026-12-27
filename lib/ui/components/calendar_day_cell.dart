import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Mirrors Android `CalendarDayCell`.
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.isCurrentMonth,
    required this.onTap,
    this.hasWorkout = false,
    this.cellSize = 40,
  });

  final int day;
  final bool isToday;
  final bool isSelected;
  final bool isCurrentMonth;
  final bool hasWorkout;
  final double cellSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background;
    if (isSelected) {
      background = AppColors.yellow;
    } else if (isToday) {
      background = AppColors.yellow.withValues(alpha: 0.2);
    } else {
      background = const Color(0x00000000);
    }

    final Color textColor;
    if (isSelected) {
      textColor = AppColors.black;
    } else if (!isCurrentMonth) {
      textColor = AppColors.white.withValues(alpha: 0.4);
    } else {
      textColor = AppColors.white;
    }

    return SizedBox(
      width: cellSize,
      height: cellSize,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              if (hasWorkout && isCurrentMonth) ...[
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.black : AppColors.yellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class IconButtonChip extends StatelessWidget {
  const IconButtonChip({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: AppColors.surfaceHigh,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(icon, color: AppColors.orange),
        ),
      ),
    );
  }
}
