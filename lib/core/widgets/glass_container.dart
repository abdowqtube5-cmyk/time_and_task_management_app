import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable glassmorphism surface (constitution Principle VIII).
///
/// Renders a clipped, translucent surface. The expensive [BackdropFilter] blur
/// pass is **optional** and gated by [AppGlass.enableBlur] so it can be disabled
/// on weak devices with ~zero performance cost — the surface still looks like
/// glass thanks to the translucent fill, gradient, and border.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color fill;
  final double borderWidth;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blur = AppGlass.blur,
    this.fill = const Color(0x22FFFFFF),
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding,
      decoration: AppTheme.glassDecoration(
        fill: fill,
        radius: borderRadius,
        borderWidth: borderWidth,
      ),
      child: child,
    );

    // Precaution for low-end devices: skip the GPU-expensive blur pass.
    if (!AppGlass.enableBlur || blur <= 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: container,
      ),
    );
  }
}
