// Glassmorphism + RTL theme tokens (Constitution Principle VIII)

import 'package:flutter/material.dart';

/// Glassmorphism surface colors with semi-transparency
class GlassColors {
  static const Color surface = Color(0x80FFFFFF); // 50% white
  static const Color surfaceStrong = Color(0xCCFFFFFF); // 80% white
  static const Color border = Color(0x33FFFFFF); // 20% white border
  static const Color borderStrong = Color(0x66FFFFFF); // 40% white border
}

/// Glassmorphism blur and elevation tokens
class GlassTokens {
  static const double blur = 10.0;
  static const double borderRadius = 16.0;
  static const double borderRadiusSmall = 12.0;
  static const double borderWidth = 1.0;
  static const double elevation = 0.0; // Glassmorphism uses blur, not elevation
}

/// App color palette for the task management feature
class AppColors {
  // Deep work block colors (Today view color semantics per Constitution)
  static const Color morningBlock = Color(0xFF4CAF50); // Green - Morning Deep Work
  static const Color eveningBlock = Color(0xFF9C27B0); // Purple - Evening Deep Work
  static const Color specificTimeTask = Color(0xFFFF9800); // Orange - Specific-time tasks

  // Status colors
  static const Color pending = Color(0xFF2196F3); // Blue
  static const Color completed = Color(0xFF4CAF50); // Green
  static const Color failed = Color(0xFFF44336); // Red

  // Surface colors
  static const Color background = Color(0xFF121212); // Dark background
  static const Color surface = Color(0xFF1E1E1E); // Dark surface
  static const Color onSurface = Color(0xFFFFFFFF); // White text on dark
  static const Color onSurfaceVariant = Color(0xFFB0B0B0); // Muted text
}

/// Text style tokens
class AppTextStyles {
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const TextStyle timeStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );
}

/// Theme data for the app
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.morningBlock,
      secondary: AppColors.eveningBlock,
      tertiary: AppColors.specificTimeTask,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      error: AppColors.failed,
      onError: AppColors.onSurface,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: const TextTheme(
      headlineLarge: AppTextStyles.headlineLarge,
      headlineMedium: AppTextStyles.headlineMedium,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      labelLarge: AppTextStyles.labelLarge,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppTextStyles.titleLarge,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.morningBlock,
      foregroundColor: AppColors.onSurface,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: GlassColors.surface,
      elevation: GlassTokens.elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GlassTokens.borderRadius),
        side: const BorderSide(color: GlassColors.border, width: GlassTokens.borderWidth),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GlassColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GlassTokens.borderRadiusSmall),
        borderSide: const BorderSide(color: GlassColors.border, width: GlassTokens.borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GlassTokens.borderRadiusSmall),
        borderSide: const BorderSide(color: GlassColors.border, width: GlassTokens.borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GlassTokens.borderRadiusSmall),
        borderSide: const BorderSide(color: GlassColors.borderStrong, width: 2.0),
      ),
      labelStyle: AppTextStyles.bodyMedium,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.morningBlock,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GlassTokens.borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.onSurface,
        side: const BorderSide(color: GlassColors.border, width: GlassTokens.borderWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GlassTokens.borderRadiusSmall),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedItemColor: AppColors.morningBlock,
      unselectedItemColor: AppColors.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(
      color: GlassColors.border,
      thickness: GlassTokens.borderWidth,
      space: 1,
    ),
  );
}