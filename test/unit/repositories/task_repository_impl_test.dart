import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

/// Repository contract test for [TaskRepositoryImpl] (constitution-mandated).
void main() {
  late TaskRepositoryImpl repo;
  const today = '2026-08-23';

  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    repo = TaskRepositoryImpl(
      HiveTaskDatasource(box, now: () => DateTime(2026, 8, 23)),
      uuid: const Uuid(),
    );
  });
  tearDown(() async { await tearDownTestHive(); });

  TaskEntity makeTask({String id = 't1', String date = today, String time = '09:00'}) =>
      TaskEntity(
        id: id,
        title: 'Write report',
        description: 'Quarterly',
        date: date,
        time: time,
        status: TaskStatus.pending,
      );

  test('addTask persists a pending task', () async {
    final saved = await repo.addTask(makeTask());
    expect(saved.id, 't1');
    expect(saved.status, TaskStatus.pending);
  });

  test('getTodayTasks applies daily-isolation filter (FR-003)', () async {
    await repo.addTask(makeTask(id: 'a', date: today));
    await repo.addTask(makeTask(id: 'b', date: '2026-08-24')); // tomorrow
    await repo.addTask(makeTask(id: 'c', date: '2026-08-22')); // yesterday
    final todayTasks = await repo.getTodayTasks();
    expect(todayTasks.map((t) => t.id), contains('a'));
    expect(todayTasks.map((t) => t.id), isNot(contains('b')));
    expect(todayTasks.map((t) => t.id), isNot(contains('c')));
    expect(todayTasks.length, 1);
  });

  test('rescheduleTask changes ONLY the date (FR-008/09)', () async {
    await repo.addTask(makeTask(id: 'a', time: '09:00'));
    final updated = await repo.rescheduleTask('a', '2026-08-25');
    expect(updated.date, '2026-08-25');
    expect(updated.time, '09:00');
    expect(updated.title, 'Write report');
    expect(updated.status, TaskStatus.pending);
  });

  test('rescheduleTask rejects a past day (FR-011)', () async {
    await repo.addTask(makeTask(id: 'a'));
    expect(
      () => repo.rescheduleTask('a', '2026-08-20'),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('retimeTask changes ONLY the time (FR-019)', () async {
    await repo.addTask(makeTask(id: 'a', date: today, time: '09:00'));
    final updated = await repo.retimeTask('a', '14:30');
    expect(updated.time, '14:30');
    expect(updated.date, today);
    expect(updated.title, 'Write report');
  });

  test('completeTask records completed/failed and rejects pending (FR-007)', () async {
    await repo.addTask(makeTask(id: 'a'));
    final done = await repo.completeTask('a', TaskStatus.completed);
    expect(done.status, TaskStatus.completed);
    expect(
      () => repo.completeTask('a', TaskStatus.pending),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('deleteTask removes the task', () async {
    await repo.addTask(makeTask(id: 'a'));
    await repo.deleteTask('a');
    final all = await repo.getTasksByDate(today);
    expect(all.map((t) => t.id), isNot(contains('a')));
  });
}
