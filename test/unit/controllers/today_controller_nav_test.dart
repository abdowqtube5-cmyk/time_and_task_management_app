import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/complete_task.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_today_tasks.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/retime_task.dart';
import 'package:time_and_task_management_app/features/task/presentation/controllers/today_controller.dart';

/// Verifies the fix for the reported freeze/exit: pressing the add (+) FAB
/// continuously must not stack routes (overlapping FAB hero flights crashed the
/// app). The controller exposes a navigable seam, so we count how many times
/// navigation is actually invoked while "pressing" repeatedly.
void main() {
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
  });

  tearDown(() async {
    await tearDownTestHive();
    Get.reset();
  });

  Future<TodayController> _controller(
    Future<dynamic>? Function(String, {bool? preventDuplicates, Map<String, String>? parameters})? navigate,
  ) async {
    final box = await Hive.openBox<TaskModel>('tasks');
    final repo = TaskRepositoryImpl(
      HiveTaskDatasource(box, now: () => DateTime(2026, 8, 23)),
      uuid: const Uuid(),
    );
    return TodayController(
      getTodayTasks: GetTodayTasksUseCase(repo),
      completeTask: CompleteTaskUseCase(repo),
      retimeTask: RetimeTaskUseCase(repo),
      navigate: navigate,
    );
  }

  test('continuous add-FAB taps navigate exactly once (re-entrancy guard)',
      () async {
    var calls = 0;
    // A future that never completes mimics a real route that is still open,
    // so the guard stays engaged and drops every repeated tap.
    final completer = Completer<dynamic>();
    final c = await _controller(
      (String route, {bool? preventDuplicates, Map<String, String>? parameters}) {
        calls++;
        return completer.future;
      },
    );

    // Simulate pressing the FAB continuously.
    for (var i = 0; i < 20; i++) {
      c.openAddTask();
    }

    // The guard must allow exactly ONE navigation; the other 19 are dropped.
    expect(calls, 1,
        reason: 're-entrancy guard must drop repeated/continuous taps');
  });
}
