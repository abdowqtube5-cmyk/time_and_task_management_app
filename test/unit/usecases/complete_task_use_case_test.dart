import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/complete_task.dart';

void main() {
  late CompleteTaskUseCase usecase;
  late TaskRepositoryImpl repo;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    repo = TaskRepositoryImpl(HiveTaskDatasource(box), uuid: const Uuid());
    usecase = CompleteTaskUseCase(repo);
  });
  tearDown(() async { await tearDownTestHive(); });

  test('records completed status (FR-007)', () async {
    await repo.addTask(TaskEntity(id: 'a', title: 'x', date: '2026-08-23', time: '09:00', status: TaskStatus.pending));
    final done = await usecase('a', TaskStatus.completed);
    expect(done.status, TaskStatus.completed);
  });

  test('records failed status (FR-007)', () async {
    await repo.addTask(TaskEntity(id: 'a', title: 'x', date: '2026-08-23', time: '09:00', status: TaskStatus.pending));
    final failed = await usecase('a', TaskStatus.failed);
    expect(failed.status, TaskStatus.failed);
  });

  test('rejects pending terminal state', () {
    expect(() => usecase('a', TaskStatus.pending), throwsA(isA<ArgumentError>()));
  });
}
