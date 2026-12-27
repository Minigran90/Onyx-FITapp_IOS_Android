import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

class BottomSheetButton {
  const BottomSheetButton({
    required this.text,
    required this.onClick,
    this.backgroundColor = AppColors.surfaceElevated,
    this.textColor = AppColors.white,
    this.height = 56,
  });

  final String text;
  final VoidCallback onClick;
  final Color backgroundColor;
  final Color textColor;
  final double height;
}

/// Mirrors Android `SimpleBottomSheet.kt`.
Future<void> showSimpleBottomSheet({
  required BuildContext context,
  String title = '',
  required List<BottomSheetButton> buttons,
  bool dismissible = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: AppColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (dismissible)
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.gray,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              if (title.isNotEmpty) ...[
                Text(title, style: AppTypography.headlineLarge.copyWith(fontSize: 22)),
                const SizedBox(height: 24),
              ],
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                SizedBox(
                  height: buttons[i].height,
                  child: Material(
                    color: buttons[i].backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        buttons[i].onClick();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Center(
                        child: Text(
                          buttons[i].text,
                          style: TextStyle(
                            color: buttons[i].textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
