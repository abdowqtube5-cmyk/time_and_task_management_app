import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// App shell scaffold enforcing the glassmorphism background + RTL layout
/// (constitution Principle VIII). All feature pages are built on top of this.
class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // RTL by default for the Arabic audience (Principle VIII).
      textDirection: TextDirection.rtl,
      child: Scaffold(
        extendBody: true,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: Container(
          decoration: AppTheme.backgroundDecoration(),
          child: SafeArea(child: body),
        ),
      ),
    );
  }
}
