import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    return GradientScaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.white),
              ),
              const Text('Profile',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(repo.userName ?? 'Athlete',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(repo.email ?? '',
                    style: const TextStyle(color: AppColors.gray)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (repo.fitnessGoal != null)
                      _pill(repo.fitnessGoal!, AppColors.yellow),
                    if (repo.experienceLevel != null)
                      _pill(repo.experienceLevel!, AppColors.gray),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              children: [
                _row('Weight',
                    '${repo.weight?.toStringAsFixed(1) ?? "—"} ${repo.weightUnit}'),
                const Divider(color: AppColors.black),
                _row('Height', '${repo.height?.toStringAsFixed(0) ?? "—"} cm'),
                const Divider(color: AppColors.black),
                _row('Age', '${repo.age ?? "—"}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: const Text(
              'FITpin / Bluetooth is not included in this Flutter port. All data stays on-device.',
              style: TextStyle(color: AppColors.gray, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          YellowButton(
            label: 'Log out',
            onPressed: () async {
              await repo.logout();
              if (!context.mounted) return;
              context.go('/login_screen');
            },
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, Color border) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Text(text, style: const TextStyle(color: AppColors.white)),
      );

  Widget _row(String label, String value) => Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.gray)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: AppColors.white, fontWeight: FontWeight.w600)),
        ],
      );
}
