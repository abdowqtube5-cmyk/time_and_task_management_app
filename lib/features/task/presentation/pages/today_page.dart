import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/task_status.dart';
import '../controllers/today_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/hourly_timeline.dart';

/// Today tab: hourly timeline with daily-isolation already applied by the
/// repository (FR-003). Shows an empty state with an add action when there are
/// no tasks (FR-021).
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('اليوم')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'todayFAB',
        onPressed: () => Get.find<TodayController>().openAddTask(),
        child: const Icon(Icons.add),
      ),
      body: GetBuilder<TodayController>(
        builder: (c) {
          if (c.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.error != null) {
            return Center(child: Text(c.error!));
          }
          if (c.tasks.isEmpty) {
            return EmptyState(
              message: 'لا مهام اليوم — اضغط + للإضافة',
            );
          }
          return HourlyTimeline(
            tasks: c.tasks,
            onRetime: c.retime,
            onStartFocus: (t) =>
                Get.toNamed(AppRoutes.focusSession,
                    preventDuplicates: true,
                    parameters: <String, String>{
                      AppRoutes.paramTaskId: t.id,
                    }),
            onComplete: (t) => c.complete(t.id, TaskStatus.completed),
          );
        },
      ),
    );
  }
}
