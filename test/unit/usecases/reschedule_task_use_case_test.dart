import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/reschedule_task.dart';

void main() {
  late RescheduleTaskUseCase usecase;
  late TaskRepositoryImpl repo;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    final box = await Hive.openBox<TaskModel>('tasks');
    repo = TaskRepositoryImpl(HiveTaskDatasource(box, now: () => DateTime(2026, 8, 23)), uuid: const Uuid());
    usecase = RescheduleTaskUseCase(repo);
  });
  tearDown(() async { await tearDownTestHive(); });

  test('changes ONLY the date (FR-008/09)', () async {
    await repo.addTask(TaskEntity(id: 'a', title: 'Fly', date: '2026-08-23', time: '09:00', status: TaskStatus.pending));
    final updated = await usecase('a', '2026-08-30');
    expect(updated.date, '2026-08-30');
    expect(updated.time, '09:00');
    expect(updated.title, 'Fly');
  });

  test('rejects a past day (FR-011)', () {
    expect(() => usecase('a', '2026-08-20'), throwsA(isA<ArgumentError>()));
  });
}
