import 'package:material_ui/material_ui.dart';

/// Onyx FIT palette — deep teal ink + turquoise / cyan accents.
class AppColors {
  AppColors._();

  // --- Base (cool teal) ---
  static const Color black = Color(0xFF061014);
  static const Color white = Color(0xFFE8F8F7);

  /// Default panel — deep teal ink.
  static const Color surface = Color(0xFF0C1E24);

  /// Raised cards / sheets.
  static const Color surfaceElevated = Color(0xFF123038);

  /// Highest chrome (capsule, chips).
  static const Color surfaceHigh = Color(0xFF1A3F48);

  /// Soft input / inset wells.
  static const Color grayRectangle = Color(0xD8142E36);

  static const Color gray = Color(0xFF8AADB4);
  static const Color bronze = Color(0xFFA8D4D0);

  // --- Accents ---
  static const Color red = Color(0xFFFF5A4A);
  static const Color blue = Color(0xFF3DD6C3); // turquoise (legacy name)
  static const Color violet = Color(0xFF2BB8B0); // deep teal
  static const Color coral = Color(0xFF1FA8A0);

  /// Primary accent — bright turquoise.
  static const Color yellow = Color(0xFF40E0D0);

  /// Secondary accent — deeper teal.
  static const Color orange = Color(0xFF14B8A6);
  static const Color green = Color(0xFF5EEAD4);

  // --- Tinted panels (turquoise / teal shades) ---
  static const Color tintLime = Color(0xFF0A2A28); // deep turquoise
  static const Color tintMint = Color(0xFF0C2428); // soft teal
  static const Color tintTeal = Color(0xFF0A2226);
  static const Color tintBlue = Color(0xFF0E2A30); // cyan panel
  static const Color tintViolet = Color(0xFF0C2026); // deep teal
  static const Color tintCoral = Color(0xFF0A1E24); // dark teal

  static const Color outline = Color(0x553DD6C3);
  static const Color outlineMint = Color(0x5514B8A6);
  static const Color outlineLime = Color(0x5540E0D0);

  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0E3A42),
      Color(0xFF0A1C22),
      black,
    ],
    stops: [0.0, 0.48, 1.0],
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [yellow, orange],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceElevated, surface],
  );

  /// Soft teal shade card.
  static const LinearGradient mintCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF164A52), tintMint],
  );

  /// Deep turquoise shade card.
  static const LinearGradient limeCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14504A), tintLime],
  );

  /// Cyan shade card.
  static const LinearGradient blueCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF164E58), tintBlue],
  );

  static const LinearGradient bottomBarFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00061014), Color(0xE0061014)],
  );

  static const LinearGradient capsuleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E4A54), Color(0xFF123038)],
  );
}
