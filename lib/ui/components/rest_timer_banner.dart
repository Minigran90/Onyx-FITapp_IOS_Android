import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

class RestTimerBanner extends StatelessWidget {
  const RestTimerBanner({
    super.key,
    required this.remainingSeconds,
    required this.onSkip,
    required this.onAdd,
  });

  final int remainingSeconds;
  final VoidCallback onSkip;
  final VoidCallback onAdd;

  String get _label {
    final m = remainingSeconds ~/ 60;
    final s = remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_bottom, color: AppColors.yellow, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Rest  $_label',
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onAdd,
            child: const Text('+15s', style: TextStyle(color: AppColors.yellow)),
          ),
          TextButton(
            onPressed: onSkip,
            child: const Text('Skip', style: TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }
}
