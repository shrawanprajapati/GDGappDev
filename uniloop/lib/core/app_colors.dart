import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand Colors. IIT Indore is the default institutional student identity.
  static Color primary = const Color(0xFF1D5A91);
  static Color accent = const Color(0xFFE6A84E);
  static Color background = const Color(0xFF081A2B);
  static Color surface = const Color(0xFF102B46);
  static Color textPrimary = const Color(0xFFF4F8FC);
  static Color textSecondary = const Color(0xFFB7C8D9);

  // Light mode keeps the same warm identity while opening the interface up.
  static const Color lightBackground = Color(0xFFF5F9FD);
  static const Color lightSurface = Color(0xFFE6F0FA);
  static const Color lightTextPrimary = Color(0xFF112B46);
  static const Color lightTextSecondary = Color(0xFF5D7185);

  static LinearGradient get brandGradient => LinearGradient(
    colors: [primary, const Color(0xFF3F86B6), accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Fixed palette for the existing club experience.
/// Club screens intentionally do not follow student/portal theme presets.
class ClubColors {
  ClubColors._();

  static const Color primary = Color(0xFFC87552);
  static const Color accent = Color(0xFFE7B15A);
  static const Color background = Color(0xFF171311);
  static const Color surface = Color(0xFF261D19);
  static const Color textPrimary = Color(0xFFFFF4E8);
  static const Color textSecondary = Color(0xFFCDBBAE);
}
