import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/workouts_list_screen.dart';
import 'bottom_hot_bar.dart';
import 'scroll_status_bar.dart';

export 'scroll_status_bar.dart' show CapsuleTitle, StatusBarScrollInset;

class MainScaffoldWithTabs extends StatefulWidget {
  const MainScaffoldWithTabs({super.key});

  @override
  State<MainScaffoldWithTabs> createState() => _MainScaffoldWithTabsState();
}

class _MainScaffoldWithTabsState extends State<MainScaffoldWithTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.screenGradient),
      child: Scaffold(
        backgroundColor: const Color(0x00000000),
        // Draw under the real system status bar (unchanged look).
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: _tab,
              children: const [
                HomeScreen(contentOnly: true),
                WorkoutsListScreen(contentOnly: true),
                HistoryScreen(contentOnly: true),
                ProfileScreen(contentOnly: true),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomInset,
              child: BottomHotBar(
                active: switch (_tab) {
                  0 => 'home',
                  1 => 'workouts',
                  2 => 'history',
                  _ => 'profile',
                },
                onHome: () => setState(() => _tab = 0),
                onWorkouts: () => setState(() => _tab = 1),
                onHistory: () => setState(() => _tab = 2),
                onProfile: () => setState(() => _tab = 3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared top bar — plain white title, same top spacing on every tab.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return CapsuleTitle(title, trailing: trailing);
  }
}
