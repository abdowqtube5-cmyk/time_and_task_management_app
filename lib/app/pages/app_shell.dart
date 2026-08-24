import 'package:flutter/material.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/glass_container.dart';
import '../../features/task/presentation/pages/today_page.dart';
import '../../features/task/presentation/pages/weekly_page.dart';

/// App shell with three tabs: Today, Weekly, and a Statistics placeholder
/// (Statistics is owned by a separate feature). Today and Weekly are implemented
/// here; the third tab shows a friendly placeholder in the glass/RTL language.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  // Today and Weekly are kept alive in the stack so their controllers persist.
  final List<Widget> _tabs = const <Widget>[
    TodayPage(),
    WeeklyPage(),
    _StatisticsPlaceholder(),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: Colors.white.withOpacity(0.08),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white60,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'اليوم'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_view_week), label: 'الأسبوع'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'الإحصائيات'),
        ],
      ),
      body: IndexedStack(index: _index, children: _tabs),
    );
  }
}

class _StatisticsPlaceholder extends StatelessWidget {
  const _StatisticsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.bar_chart, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text('الإحصائيات', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('قريبًا — ميزة قادمة في تحديث لاحق',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
