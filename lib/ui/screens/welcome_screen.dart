import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _opacity = CurvedAnimation(parent: _fade, curve: Curves.easeOut);
    _fade.forward();
    _boot();
  }

  Future<void> _boot() async {
    // Keep splash content visible long enough to read title + loader.
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    final repo = context.read<AppRepository>();
    if (!repo.isLoggedIn || repo.isFirstLaunch) {
      await repo.enterApp();
    }
    if (!mounted) return;
    if (!repo.isSetupCompleted) {
      context.go('/setup_screen');
    } else {
      context.go('/main_tabs');
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.screenGradient),
      child: Scaffold(
        backgroundColor: const Color(0x00000000),
        body: FadeTransition(
          opacity: _opacity,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/brand/kozoroh_withoutbackground.png',
                  height: 140,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.landscape,
                    size: 100,
                    color: AppColors.yellow,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'ONYX FIT',
                  style: AppTypography.displayLarge.copyWith(
                    fontSize: 34,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.yellow,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
