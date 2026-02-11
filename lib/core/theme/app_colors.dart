import 'dart:ui';

/// Custom color tokens from the UI design spec.
/// Colors that map to Material 3 ColorScheme are applied in [AppTheme].
/// Colors without a direct ColorScheme equivalent live here.
class AppColors {
  AppColors._();

  // --- Feedback ---
  static const success = Color(0xFF8BA89A);
  static const successContainer = Color(0xFFA3BDAF);

  // --- Hearts ---
  static const heart = Color(0xFFC48A7A);
  static const heartEmpty = Color(0xFFDDD5CD);

  // --- Potion rarity accents ---
  static const potionRare = Color(0xFF7C8B9A);
  static const potionEpic = Color(0xFF9A7CB0);
  static const potionLegendary = Color(0xFFB09A5C);
}
