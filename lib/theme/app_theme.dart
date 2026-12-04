import 'package:flutter/material.dart';

/// لوحة الألوان الحليبية الأنيقة (حليبي غامق + حليبي مائل إلى الأبيض)
class AppColors {
  AppColors._();

  // --- المظهر الحليبي الفاتح (الحليبي المائل إلى الأبيض) ---
  static const Color milkyOffWhite = Color(0xFFFAF7F2);
  static const Color milkySurface = Color(0xFFFFFFFF);
  static const Color milkyCream = Color(0xFFF3EDE3);
  static const Color milkyBorder = Color(0xFFE5DDD0);

  // --- الحليبي الغامق (الأساسي والثانوي) ---
  static const Color darkMilky = Color(0xFF5C4D42);
  static const Color darkMilkyDeep = Color(0xFF3E332B);
  static const Color darkMilkyMuted = Color(0xFF8C7A6B);
  static const Color darkMilkySoft = Color(0xFFEAE1D5);

  // --- المظهر الحليبي الغامق (الوضع الليلي) ---
  static const Color nightMilkyBg = Color(0xFF1D1A17);
  static const Color nightMilkySurface = Color(0xFF28231F);
  static const Color nightMilkyCard = Color(0xFF322C27);
  static const Color nightMilkyBorder = Color(0xFF423A33);
  static const Color nightMilkyAccent = Color(0xFFE6DDD0);
  static const Color nightMilkyMuted = Color(0xFFA8998B);

  // --- ألوان الحالات والأولويات المتناغمة ---
  static const Color priorityHigh = Color(0xFFB85D43);
  static const Color priorityMedium = Color(0xFFC48F4B);
  static const Color priorityLow = Color(0xFF6B8A73);
  static const Color successSage = Color(0xFF5F8267);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.milkyOffWhite,
      colorScheme: const ColorScheme.light(
        primary: AppColors.darkMilky,
        onPrimary: AppColors.milkyOffWhite,
        primaryContainer: AppColors.darkMilkySoft,
        onPrimaryContainer: AppColors.darkMilkyDeep,
        secondary: AppColors.darkMilkyMuted,
        onSecondary: Colors.white,
        surface: AppColors.milkySurface,
        onSurface: AppColors.darkMilkyDeep,
        surfaceContainerHighest: AppColors.milkyCream,
        outline: AppColors.milkyBorder,
        error: AppColors.priorityHigh,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.milkyOffWhite,
        foregroundColor: AppColors.darkMilkyDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.milkySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.milkyBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.darkMilky,
        foregroundColor: AppColors.milkyOffWhite,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.milkyCream,
        hintStyle: const TextStyle(color: AppColors.darkMilkyMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.milkyBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkMilky, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.milkySurface,
        indicatorColor: AppColors.darkMilkySoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.darkMilkyDeep : AppColors.darkMilkyMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.darkMilky : AppColors.darkMilkyMuted,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.milkyBorder,
        thickness: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.nightMilkyBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.nightMilkyAccent,
        onPrimary: AppColors.nightMilkyBg,
        primaryContainer: AppColors.nightMilkyCard,
        onPrimaryContainer: AppColors.nightMilkyAccent,
        secondary: AppColors.nightMilkyMuted,
        onSecondary: AppColors.nightMilkyBg,
        surface: AppColors.nightMilkySurface,
        onSurface: AppColors.nightMilkyAccent,
        surfaceContainerHighest: AppColors.nightMilkyCard,
        outline: AppColors.nightMilkyBorder,
        error: AppColors.priorityHigh,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.nightMilkyBg,
        foregroundColor: AppColors.nightMilkyAccent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.nightMilkySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.nightMilkyBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.nightMilkyAccent,
        foregroundColor: AppColors.nightMilkyBg,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.nightMilkyCard,
        hintStyle: const TextStyle(color: AppColors.nightMilkyMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.nightMilkyBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.nightMilkyAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.nightMilkySurface,
        indicatorColor: AppColors.nightMilkyCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.nightMilkyAccent : AppColors.nightMilkyMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.nightMilkyAccent : AppColors.nightMilkyMuted,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.nightMilkyBorder,
        thickness: 1,
      ),
    );
  }
}
