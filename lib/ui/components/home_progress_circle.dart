import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Segmented ring — mirrors Android `HomeScreenProgressCircle` (no FITpin).
class HomeProgressCircle extends StatelessWidget {
  const HomeProgressCircle({
    super.key,
    required this.progress,
    required this.value,
    this.circleParts = 7,
    this.size = 230,
    this.label = 'streak',
  });

  final double progress;
  final int value;
  final int circleParts;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final parts = circleParts.clamp(1, 31);
    final filled = (progress.clamp(0.0, 1.0) * parts).round().clamp(0, parts);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _SegmentRingPainter(
              parts: parts,
              filled: filled,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 46,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 16, color: AppColors.gray),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

typedef ProgressCircleWithParticles = HomeProgressCircle;

class _SegmentRingPainter extends CustomPainter {
  _SegmentRingPainter({required this.parts, required this.filled});

  final int parts;
  final int filled;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final diameter = size.shortestSide - stroke;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: diameter,
      height: diameter,
    );
    /// Mirrors Android `FitPinHomeSync.CIRCLE_GAP_DEG`.
    final gap = parts <= 1 ? 0.0 : 20.0;
    final sweep = (360.0 - gap * parts) / parts;
    // Gap centered at top → start slightly after -90°
    final baseStart = -90.0 + gap / 2;

    for (var i = 0; i < parts; i++) {
      final paint = Paint()
        ..color = i < filled ? AppColors.yellow : AppColors.surfaceHigh
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        (baseStart + i * (sweep + gap)) * math.pi / 180,
        sweep * math.pi / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentRingPainter oldDelegate) =>
      oldDelegate.parts != parts || oldDelegate.filled != filled;
}
