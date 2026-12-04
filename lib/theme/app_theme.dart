import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color priorityHigh = Colors.redAccent;
  static const Color priorityMedium = Colors.orangeAccent;
  static const Color priorityLow = Colors.blueAccent;
  static const Color nightMilkyMuted = Colors.white54;
  static const Color darkMilkyMuted = Colors.black54;
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: AppColors.primary,
      );
}