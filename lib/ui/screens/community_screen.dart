import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

/// Local-only community UI (same surface as Android; no cloud friends).
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        const ScreenHeader(title: 'Community'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            children: [
              SurfaceCard(
                onTap: () {},
                child: const Row(
                  children: [
                    Icon(Icons.people_alt_outlined, color: AppColors.yellow),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('Your Friends',
                          style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.gray),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Challenges',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly Volume Race',
                        style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    const Text(
                      'Compete locally — cloud sync is disabled in this Flutter build.',
                      style: TextStyle(color: AppColors.gray, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.black,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 0.35,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.yellow,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Leaderboard',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...[
                ('You', AppColors.yellow, '1'),
                ('Alex', AppColors.gray, '2'),
                ('Sam', AppColors.bronze, '3'),
              ].map(
                (row) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SurfaceCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: row.$2,
                          foregroundColor: AppColors.black,
                          radius: 16,
                          child: Text(row.$3,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Text(row.$1,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600)),
                        const Spacer(),
                        const Icon(Icons.emoji_events_outlined,
                            color: AppColors.gray, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (contentOnly) return body;
    return GradientScaffold(body: body);
  }
}
