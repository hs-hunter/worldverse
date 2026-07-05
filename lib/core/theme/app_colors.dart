import 'package:flutter/material.dart';

/// WorldVerse brand palette. Chosen to evoke "planet from orbit":
/// deep space blues/purples with a bright cyan-teal accent.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3D5AFE);
  static const Color primaryDark = Color(0xFF7C4DFF);
  static const Color accent = Color(0xFF00E5C7);

  static const Color spaceDark = Color(0xFF0A0E21);
  static const Color spaceDarker = Color(0xFF060812);
  static const Color spaceMid = Color(0xFF141A34);

  static const Color lightBg = Color(0xFFF3F5FC);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static const List<Color> globeGradient = [
    Color(0xFF3D5AFE),
    Color(0xFF7C4DFF),
    Color(0xFF00E5C7),
  ];

  static const List<Color> darkBgGradient = [
    spaceDarker,
    spaceDark,
    spaceMid,
  ];

  static const List<Color> lightBgGradient = [
    Color(0xFFEFF3FF),
    Color(0xFFE6EEFF),
    Color(0xFFFFFFFF),
  ];

  // Glass surfaces
  static Color glassLight = Colors.white.withOpacity(0.55);
  static Color glassDark = Colors.white.withOpacity(0.08);
  static Color glassBorderLight = Colors.white.withOpacity(0.6);
  static Color glassBorderDark = Colors.white.withOpacity(0.14);

  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFFF5252);
}
