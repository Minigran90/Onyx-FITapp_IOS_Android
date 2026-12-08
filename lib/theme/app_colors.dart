import 'package:material_ui/material_ui.dart';

/// Mirrors Android `AppColors.kt`.
class AppColors {
  AppColors._();

  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color gray = Color(0xFF8A8A8A);
  static const Color grayRectangle = Color(0xD82D2D2D);
  static const Color red = Color(0xFFE53935);
  static const Color blue = Color(0xFF2196F3);
  static const Color orange = Color(0xFFFF9800);
  static const Color yellow = Color(0xFFFFC107);
  static const Color green = Color(0xFF00FF09);
  static const Color bronze = Color(0xFFCD7F32);

  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surface, black],
  );
}
