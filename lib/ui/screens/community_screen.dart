import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

/// Clean local-only Community tab (no Firebase / fake leaderboard).
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(title: 'Community'),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, contentOnly ? 140 : 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: AppColors.mintCardGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outlineMint),
                  ),
                  child: const Icon(
                    Icons.groups_outlined,
                    color: AppColors.orange,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Community',
                  style: AppTypography.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Friends and leaderboards are not available in local mode.',
                  style: AppTypography.bodyMedium.copyWith(fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (contentOnly) return body;
    return GradientScaffold(body: body);
  }
}
