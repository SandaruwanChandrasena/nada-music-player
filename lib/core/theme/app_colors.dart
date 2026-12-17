import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Surfaces
  static const Color background = Color(0xFF0D0F12);
  static const Color surface = Color(0xFF17191D);
  static const Color card = Color(0xFF22252A);

  // Orange
  static const Color primary = Color(0xFFF58A32);
  static const Color glow = Color(0xFFFF9F43);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8BBC2);
  static const Color textMuted = Color(0xFF8A8F99);

  // Lines and errors
  static const Color divider = Color(0xFF34373D);
  static const Color error = Color(0xFFE85D5D);

  // Glass (white at 8% fill, 15% border)
  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);

  // Gradients (only for important things)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9F43), Color(0xFFF16A13), Color(0xFFB9430B)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF29221E), Color(0xFF17191D), Color(0xFF101114)],
  );

  static const LinearGradient artworkFallbackGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3B2014), Color(0xFF17191D)],
  );
}