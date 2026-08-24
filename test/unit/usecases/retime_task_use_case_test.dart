import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/retime_task.dart';

void main() {
  late RetimeTaskUseCase usecase;
  late TaskRepositoryImpl repo;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    repo = TaskRepositoryImpl(HiveTaskDatasource(box), uuid: const Uuid());
    usecase = RetimeTaskUseCase(repo);
  });
  tearDown(() async { await tearDownTestHive(); });

  test('changes ONLY the time (FR-019)', () async {
    await repo.addTask(TaskEntity(id: 'a', title: 'Call', date: '2026-08-23', time: '09:00', status: TaskStatus.pending));
    final updated = await usecase('a', '15:45');
    expect(updated.time, '15:45');
    expect(updated.date, '2026-08-23');
    expect(updated.title, 'Call');
    expect(updated.status, TaskStatus.pending);
  });

  test('rejects invalid time format', () {
    expect(() => usecase('a', '3pm'), throwsA(isA<ArgumentError>()));
  });
}
