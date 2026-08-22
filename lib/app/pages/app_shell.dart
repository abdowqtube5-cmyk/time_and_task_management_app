// AppShell - Main App Shell with 3-tab Bottom Navigation (Constitution Principle IV)

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/glass_container.dart';
import '../../features/task/presentation/pages/today_page.dart';
import '../../features/task/presentation/pages/weekly_page.dart';
import 'app_pages.dart';

/// Main app shell with bottom navigation
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'إدارة الوقت والمهام',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: AppPages.today,
      getPages: AppPages.pages,
      defaultTransition: Transition.noTransition,
      // RTL by default for Arabic users (Constitution Principle VIII)
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
    );
  }
}

/// Root widget with bottom navigation
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return const _AppRootContent();
  }
}

class _AppRootContent extends StatefulWidget {
  const _AppRootContent();

  @override
  State<_AppRootContent> createState() => _AppRootContentState();
}

class _AppRootContentState extends State<_AppRootContent> {
  int _currentIndex = 0;

  final List<String> _routes = [
    AppPages.today,
    AppPages.weekly,
    AppPages.statistics,
  ];

  final List<BottomNavigationBarItem> _items = const [
    BottomNavigationBarItem(
      icon: Icon(Icons.today_outlined),
      activeIcon: Icon(Icons.today),
      label: 'اليوم',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.calendar_month_outlined),
      activeIcon: Icon(Icons.calendar_month),
      label: 'الأسبوع',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.analytics_outlined),
      activeIcon: Icon(Icons.analytics),
      label: 'الإحصائيات',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Navigator(
        key: Get.nestedKey(1),
        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => _buildPage(settings.name ?? AppPages.today),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildPage(String route) {
    switch (route) {
      case AppPages.today:
        return const TodayPage();
      case AppPages.weekly:
        return const WeeklyPage();
      case AppPages.statistics:
        return const _StatisticsPlaceholder();
      default:
        return const TodayPage();
    }
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      borderRadius: 28,
      blur: 20,
      color: GlassColors.surfaceStrong,
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          Get.offNamed(_routes[index]);
        },
        items: _items,
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.morningBlock,
        unselectedItemColor: AppColors.onSurfaceVariant,
        selectedLabelStyle: AppTextStyles.labelLarge.copyWith(fontSize: 12),
        unselectedLabelStyle: AppTextStyles.labelLarge.copyWith(fontSize: 12),
      ),
    );
  }
}

/// Statistics placeholder page (owned by a different feature)
class _StatisticsPlaceholder extends StatelessWidget {
  const _StatisticsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'الإحصائيات',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'قريباً...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}