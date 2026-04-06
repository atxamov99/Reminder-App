import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light tema
  static const Color lightPrimary = Color(0xFF007AFF);
  static const Color lightSecondary = Color(0xFF5856D6);
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceGlass = Color(0xA6FFFFFF); // 65% oq
  static const Color lightBorder = Color(0x66FFFFFF);       // 40% oq
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightError = Color(0xFFFF3B30);
  static const Color lightSuccess = Color(0xFF34C759);
  static const Color lightWarning = Color(0xFFFF9500);

  // Dark tema
  static const Color darkPrimary = Color(0xFF0A84FF);
  static const Color darkSecondary = Color(0xFF5E5CE6);
  static const Color darkBackground = Color(0xFF0A0A0F);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceGlass = Color(0x14FFFFFF); // 8% oq
  static const Color darkBorder = Color(0x26FFFFFF);       // 15% oq
  static const Color darkOnPrimary = Color(0xFFFFFFFF);
  static const Color darkError = Color(0xFFFF453A);
  static const Color darkSuccess = Color(0xFF30D158);
  static const Color darkWarning = Color(0xFFFF9F0A);

  // Gradient (light)
  static const List<Color> lightGradient = [
    Color(0xFFE8F0FF),
    Color(0xFFF5E8FF),
    Color(0xFFFFE8F5),
  ];

  // Gradient (dark)
  static const List<Color> darkGradient = [
    Color(0xFF0A0A0F),
    Color(0xFF0D0A1A),
    Color(0xFF0A0D1A),
  ];

  // Kategoriya ranglari
  static const Map<String, Color> categoryColors = {
    'general': Color(0xFF8E8E93),
    'health':  Color(0xFF34C759),
    'work':    Color(0xFF007AFF),
    'home':    Color(0xFFFF9500),
    'study':   Color(0xFFAF52DE),
  };
}
