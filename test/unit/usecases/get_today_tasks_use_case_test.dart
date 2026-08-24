import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_today_tasks.dart';

void main() {
  late GetTodayTasksUseCase usecase;
  late TaskRepositoryImpl repo;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    repo = TaskRepositoryImpl(HiveTaskDatasource(box, now: () => DateTime(2026, 8, 23)), uuid: const Uuid());
    usecase = GetTodayTasksUseCase(repo);
  });
  tearDown(() async { await tearDownTestHive(); });

  Future<void> seed(String id, String date) => repo.addTask(TaskEntity(
        id: id,
        title: id,
        date: date,
        time: '09:00',
        status: TaskStatus.pending,
      ));

  test('returns only today tasks (daily isolation, FR-003)', () async {
    await seed('a', '2026-08-23');
    await seed('b', '2026-08-24');
    await seed('c', '2026-08-22');
    final today = await usecase();
    expect(today.map((t) => t.id), contains('a'));
    expect(today.map((t) => t.id), isNot(contains('b')));
    expect(today.map((t) => t.id), isNot(contains('c')));
  });
}
