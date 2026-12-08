import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            const Spacer(),
            Image.asset(
              'assets/brand/panter_withoutbackground.png',
              height: 120,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.pets, size: 100, color: AppColors.yellow),
            ),
            const SizedBox(height: 24),
            const Text(
              'ONYX FIT',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Train smarter. Track locally.',
              style: TextStyle(color: AppColors.gray, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            YellowButton(
              label: 'Get Started',
              onPressed: () async {
                await context.read<AppRepository>().completeFirstLaunch();
                if (!context.mounted) return;
                context.go('/login_screen');
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await context.read<AppRepository>().completeFirstLaunch();
                if (!context.mounted) return;
                context.go('/login_screen');
              },
              child: const Text(
                'I already have an account',
                style: TextStyle(color: AppColors.yellow),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
