import 'package:flutter/material.dart';

/// Glassmorphism + RTL theme tokens (constitution Principle VIII).
class AppTheme {
  // Default glassmorphism blur radius (Principle VIII). Only applied when
  // [AppGlass.enableBlur] is true.
  static const double glassBlur = 6.0;

  // Today-view color semantics — matches DESIGN.md "Semantic Task Palette".
  static const Color morningDeepWork = Color(0xFF4ADE80); // Neon-soft Green
  static const Color eveningDeepWork = Color(0xFFC084FC); // Neon-soft Purple
  static const Color specificTime = Color(0xFFFB923C); // Neon-soft Orange
  static const Color glassBorder = Color(0xFFFFFFFF);

  // App background gradient (used behind the glass layers).
  static const List<Color> backgroundGradient = <Color>[
    Color(0xFF1B2A4A),
    Color(0xFF0E1626),
  ];

  static ThemeData get lightOnDark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Cairo', // RTL-friendly Arabic font fallback
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.dark(
          primary: morningDeepWork,
          secondary: eveningDeepWork,
          tertiary: specificTime,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 15),
        ),
      );

  /// Builds the standard glass decoration used by [GlassContainer].
  static BoxDecoration glassDecoration({
    Color fill = const Color(0x22FFFFFF),
    double radius = 20,
    double borderWidth = 1,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: glassBorder.withOpacity(0.35), width: borderWidth),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Colors.white.withOpacity(0.18),
          Colors.white.withOpacity(0.04),
        ],
      ),
    );
  }

  /// Diffused "neon-soft" outer glow (DESIGN.md "Elevation & Depth") used by
  /// deep-work blocks and task cards on the Today timeline: a low-opacity,
  /// wide-blur shadow in the element's semantic color instead of a plain
  /// black shadow.
  static List<BoxShadow> glow(
    Color color, {
    double blur = 20,
    double opacity = 0.32,
  }) {
    return <BoxShadow>[
      BoxShadow(color: color.withOpacity(opacity), blurRadius: blur, spreadRadius: 0),
    ];
  }

  static BoxDecoration backgroundDecoration() => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: backgroundGradient,
        ),
      );
}

/// Runtime toggle for the glassmorphism blur — a precaution for low-end devices.
///
/// [BackdropFilter] (the blur pass) is the only GPU-expensive part of the
/// glass look. When [enableBlur] is false, [GlassContainer] skips it entirely
/// and keeps just a translucent fill + border, which still reads as "glass"
/// but costs ~zero backdrop compositing. Flip [enableBlur] to `true` on
/// capable devices for the full blur.
class AppGlass {
  static bool enableBlur = false;
  static const double blur = AppTheme.glassBlur;
}