import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class BottomHotBar extends StatelessWidget {
  const BottomHotBar({
    super.key,
    required this.active,
    required this.onHome,
    required this.onWorkouts,
    required this.onHistory,
    required this.onCommunity,
  });

  final String active;
  final VoidCallback onHome;
  final VoidCallback onWorkouts;
  final VoidCallback onHistory;
  final VoidCallback onCommunity;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.black,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(Icons.home_outlined, 'Home', active == 'home', onHome),
          _item(Icons.fitness_center, 'Workouts', active == 'workouts', onWorkouts),
          _item(Icons.calendar_month, 'History', active == 'history', onHistory),
          _item(Icons.people_outline, 'Community', active == 'community', onCommunity),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String label, bool selected, VoidCallback onTap) {
    final color = selected ? AppColors.yellow : AppColors.gray;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
