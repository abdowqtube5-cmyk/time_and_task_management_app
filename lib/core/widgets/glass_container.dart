// GlassContainer - Glassmorphism container widget (Constitution Principle VIII)

import 'package:flutter/material.dart';
import 'dart:ui' show ImageFilter;
import '../theme/tokens.dart';

/// A glassmorphism container using ClipRRect + BackdropFilter(blur: 10)
/// as mandated by the Constitution Principle VIII.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.blur,
    this.color,
    this.borderColor,
    this.borderWidth,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? blur;
  final Color? color;
  final Color? borderColor;
  final double? borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? GlassTokens.borderRadius;
    final effectiveBlur = blur ?? GlassTokens.blur;
    final effectiveColor = color ?? GlassColors.surface;
    final effectiveBorderColor = borderColor ?? GlassColors.border;
    final effectiveBorderWidth = borderWidth ?? GlassTokens.borderWidth;

    final container = ClipRRect(
      borderRadius: BorderRadius.circular(effectiveBorderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: effectiveBlur, sigmaY: effectiveBlur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveColor,
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            border: Border.all(
              color: effectiveBorderColor,
              width: effectiveBorderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(effectiveBorderRadius),
        child: container,
      );
    }

    return Container(
      margin: margin,
      child: container,
    );
  }
}

/// A glassmorphism card specifically for task items
class GlassTaskCard extends StatelessWidget {
  const GlassTaskCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: margin,
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

/// A glassmorphism sheet for bottom sheets and dialogs
class GlassBottomSheet extends StatelessWidget {
  const GlassBottomSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.maxHeight,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      color: GlassColors.surfaceStrong,
      borderRadius: GlassTokens.borderRadius,
      blur: GlassTokens.blur,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.7,
        ),
        child: SingleChildScrollView(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Glassmorphism app scaffold with RTL support
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.extendBody = true,
    this.backgroundColor,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final bool extendBody;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // RTL by default for Arabic users (Constitution Principle VIII)
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor ?? AppColors.background,
        extendBody: extendBody,
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}