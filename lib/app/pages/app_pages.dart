// AppPages - GetX Route Table (Constitution Principle IV)

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../features/task/presentation/pages/today_page.dart';
import '../../features/task/presentation/pages/weekly_page.dart';
import '../../features/task/presentation/pages/task_add_page.dart';
import '../../features/task/presentation/pages/focus_session_page.dart';
import '../../features/task/presentation/bindings/today_binding.dart';
import '../../features/task/presentation/bindings/weekly_binding.dart';
import '../../features/task/presentation/bindings/task_add_binding.dart';
import '../../features/task/presentation/bindings/focus_session_binding.dart';

/// App route definitions using GetX routing exclusively (Constitution Principle IV)
class AppPages {
  static const String today = '/today';
  static const String weekly = '/weekly';
  static const String taskAdd = '/task/add';
  static const String focusSession = '/focus-session';
  static const String statistics = '/statistics'; // Placeholder for future feature

  static final List<GetPage> pages = [
    GetPage(
      name: today,
      page: () => const TodayPage(),
      binding: TodayBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: weekly,
      page: () => const WeeklyPage(),
      binding: WeeklyBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: taskAdd,
      page: () => const TaskAddPage(),
      binding: TaskAddBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: focusSession,
      page: () => const FocusSessionPage(),
      binding: FocusSessionBinding(),
      transition: Transition.rightToLeft,
    ),
    // Statistics placeholder - owned by a different feature
    GetPage(
      name: statistics,
      page: () => const _StatisticsPlaceholder(),
      transition: Transition.noTransition,
    ),
  ];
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