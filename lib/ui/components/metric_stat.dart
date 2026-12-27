import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Mirrors Android `MetricStat.kt`.
class MetricStat extends StatelessWidget {
  const MetricStat({
    super.key,
    required this.value,
    required this.label,
    this.valueSize = 28,
    this.labelSize = 12,
    this.width,
    this.height,
    this.verticalPadding = 0,
  });

  final String value;
  final String label;
  final double valueSize;
  final double labelSize;
  final double? width;
  final double? height;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: valueSize,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.visible,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: labelSize, color: AppColors.gray),
            ),
          ],
        ),
      ),
    );
  }
}
