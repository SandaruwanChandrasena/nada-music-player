import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Surfaces
  static const Color background = Color(0xFF111418);
  static const Color surface = Color(0xFF181D21);
  static const Color card = Color(0xFF20272B);

  // Teal
  static const Color primary = Color(0xFF19C6B3);
  static const Color glow = Color(0xFF73E0CF); // mint

  // Text
  static const Color textPrimary = Color(0xFFF1F5F5);
  static const Color textSecondary = Color(0xFF9AA7A7);
  static const Color textMuted = Color(0xFF849292);

  // Lines and errors
  static const Color divider = Color(0xFF2F383D);
  static const Color error = Color(0xFFE85D5D);

  // Glass (white at 8% fill, 15% border)
  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);

  // Gradients (only for important things)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF73E0CF), Color(0xFF19C6B3), Color(0xFF0E7F74)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A2C2B), Color(0xFF181D21), Color(0xFF111418)],
  );

  static const LinearGradient artworkFallbackGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0F3A36), Color(0xFF181D21)],
  );
}