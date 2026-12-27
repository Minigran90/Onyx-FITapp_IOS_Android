import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Reserves the system status-bar height inside a scroll view so content
/// scrolls under the real Android status bar without changing its look.
class StatusBarScrollInset extends StatelessWidget {
  const StatusBarScrollInset({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;
    return SizedBox(height: top > 0 ? top : 28);
  }
}

/// Plain white page title — shared size / top spacing on every tab.
class CapsuleTitle extends StatelessWidget {
  const CapsuleTitle(
    this.title, {
    super.key,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
      child: SizedBox(
        height: 40,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.displayLarge.copyWith(
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
