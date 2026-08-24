import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/add_task.dart';

void main() {
  late AddTaskUseCase usecase;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    usecase = AddTaskUseCase(TaskRepositoryImpl(
      HiveTaskDatasource(box, now: () => DateTime(2026, 8, 23)),
      uuid: const Uuid(),
    ));
  });
  tearDown(() async { await tearDownTestHive(); });

  test('adds a valid pending task', () async {
    final saved = await usecase(TaskEntity(
      id: 'a',
      title: 'Deep work',
      date: '2026-08-23',
      time: '09:00',
      status: TaskStatus.pending,
    ));
    expect(saved.title, 'Deep work');
    expect(saved.status, TaskStatus.pending);
  });

  test('rejects empty title', () {
    expect(
      () => usecase(TaskEntity(
        id: 'a',
        title: '',
        date: '2026-08-23',
        time: '09:00',
        status: TaskStatus.pending,
      )),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects non-pending status on creation', () {
    expect(
      () => usecase(TaskEntity(
        id: 'a',
        title: 'x',
        date: '2026-08-23',
        time: '09:00',
        status: TaskStatus.completed,
      )),
      throwsA(isA<ArgumentError>()),
    );
  });
}
