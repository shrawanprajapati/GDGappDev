import 'package:flutter/material.dart';

/// Google Developer Group brand colors.
class GdgColors {
  GdgColors._();

  // Google brand
  static const Color blue = Color(0xFF4285F4);
  static const Color red = Color(0xFFEA4335);
  static const Color yellow = Color(0xFFFBBC04);
  static const Color green = Color(0xFF34A853);

  // All four Google colors for decorations
  static const List<Color> googleColors = [blue, red, yellow, green];
}

/// Keep the original pixel art and adjust surfaces and text for readability.
class GdgPalette {
  const GdgPalette(this.dark, {this.tint});
  final bool dark;
  final Color? tint;

  Color _surface(Color base, double opacity) =>
      tint == null ? base : Color.lerp(base, tint, opacity)!;
  Color get background => _surface(
    dark ? const Color(0xFF12141A) : const Color(0xFFFAFAFA),
    dark ? .14 : .04,
  );
  Color get surface =>
      _surface(dark ? const Color(0xFF20232B) : Colors.white, dark ? .22 : 0);
  Color get cardBorder =>
      _surface(dark ? const Color(0xFF434754) : const Color(0xFFE0E0E0), .26);
  Color get textPrimary =>
      dark ? const Color(0xFFF1F3FC) : const Color(0xFF1A1A2E);
  Color get textSecondary =>
      dark ? const Color(0xFFBEC4D1) : const Color(0xFF5F6368);

  Color ink(Color accent) => switch (accent) {
    GdgColors.blue => dark ? const Color(0xFFAECBFA) : const Color(0xFF185ABC),
    GdgColors.red => dark ? const Color(0xFFF6AEA9) : const Color(0xFFB3261E),
    GdgColors.green => dark ? const Color(0xFF92DFAB) : const Color(0xFF137333),
    _ => dark ? const Color(0xFFFDD663) : const Color(0xFF865600),
  };
}
