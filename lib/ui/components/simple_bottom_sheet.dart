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
      final actions = buttons
          .where((b) => b.backgroundColor != AppColors.red)
          .toList();
      final destructive = buttons
          .where((b) => b.backgroundColor == AppColors.red)
          .toList();

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                      color: AppColors.gray.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              if (title.isNotEmpty) ...[
                Text(
                  title,
                  style: AppTypography.titleLarge.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 16),
              ],
              if (actions.isNotEmpty)
                _SheetGroup(
                  children: [
                    for (var i = 0; i < actions.length; i++)
                      _SheetRow(
                        label: actions[i].text,
                        color: actions[i].textColor,
                        showDivider: i < actions.length - 1,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          actions[i].onClick();
                        },
                      ),
                  ],
                ),
              if (destructive.isNotEmpty) ...[
                if (actions.isNotEmpty) const SizedBox(height: 12),
                _SheetGroup(
                  borderColor: AppColors.red.withValues(alpha: 0.35),
                  children: [
                    for (var i = 0; i < destructive.length; i++)
                      _SheetRow(
                        label: destructive[i].text,
                        color: AppColors.red,
                        showDivider: i < destructive.length - 1,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          destructive[i].onClick();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _SheetGroup extends StatelessWidget {
  const _SheetGroup({
    required this.children,
    this.borderColor = AppColors.outline,
  });

  final List<Widget> children;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.label,
    required this.color,
    required this.onTap,
    required this.showDivider,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: const Color(0x00000000),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: AppTypography.bodyLarge.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.outline.withValues(alpha: 0.55),
          ),
      ],
    );
  }
}
