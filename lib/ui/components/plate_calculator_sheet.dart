import 'package:material_ui/material_ui.dart';

import '../../data/training_math.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

Future<void> showPlateCalculator({
  required BuildContext context,
  required double totalWeight,
  required double barWeight,
  required String unit,
}) {
  final load = platesForBar(totalWeight, barWeight: barWeight);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Plates per side', style: AppTypography.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Bar ${barWeight.toStringAsFixed(barWeight % 1 == 0 ? 0 : 1)} $unit'
                '  ·  total ${totalWeight.toStringAsFixed(totalWeight % 1 == 0 ? 0 : 1)} $unit',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.gray),
              ),
              const SizedBox(height: 16),
              if (load.platesPerSide.isEmpty)
                Text(
                  totalWeight <= barWeight
                      ? 'Weight is at or below the bar.'
                      : 'No standard plates fit this load.',
                  style: AppTypography.bodyLarge,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in load.platesPerSide)
                      Chip(
                        backgroundColor: AppColors.surface,
                        label: Text(
                          p % 1 == 0 ? p.toInt().toString() : p.toString(),
                          style: const TextStyle(color: AppColors.white),
                        ),
                      ),
                  ],
                ),
              if (!load.exact) ...[
                const SizedBox(height: 12),
                Text(
                  'Remainder ${load.remainder.toStringAsFixed(2)} $unit per side',
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.red),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
