import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../screens/community_screen.dart';
import '../screens/home_screen.dart';
import '../screens/history_screen.dart';
import '../screens/workouts_list_screen.dart';
import 'bottom_hot_bar.dart';

class MainScaffoldWithTabs extends StatefulWidget {
  const MainScaffoldWithTabs({super.key});

  @override
  State<MainScaffoldWithTabs> createState() => _MainScaffoldWithTabsState();
}

class _MainScaffoldWithTabsState extends State<MainScaffoldWithTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.screenGradient),
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _tab,
            children: const [
              HomeScreen(contentOnly: true),
              WorkoutsListScreen(contentOnly: true),
              HistoryScreen(contentOnly: true),
              CommunityScreen(contentOnly: true),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomHotBar(
        active: switch (_tab) {
          0 => 'home',
          1 => 'workouts',
          2 => 'history',
          _ => 'community',
        },
        onHome: () => setState(() => _tab = 0),
        onWorkouts: () => setState(() => _tab = 1),
        onHistory: () => setState(() => _tab = 2),
        onCommunity: () => setState(() => _tab = 3),
      ),
    );
  }
}

/// Shared top bar: title + profile shortcut.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ?trailing,
          IconButton(
            onPressed: () => context.push('/profile_screen'),
            icon: const Icon(Icons.person_outline, color: AppColors.yellow),
          ),
        ],
      ),
    );
  }
}
