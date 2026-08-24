import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/models/weekly_draft_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/weekly_draft_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/save_draft.dart';

void main() {
  late SaveDraftUseCase usecase;
  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WeeklyDraftModelAdapter());
    final tasksBox = await Hive.openBox<TaskModel>('tasks');
    final draftsBox = await Hive.openBox<WeeklyDraftModel>('weeklyDrafts');
    usecase = SaveDraftUseCase(WeeklyDraftRepositoryImpl(
      HiveTaskDatasource(tasksBox),
      draftsBox,
      uuid: const Uuid(),
    ));
  });
  tearDown(() async { await tearDownTestHive(); });

  test('saves a valid draft', () async {
    final saved = await usecase(WeeklyDraftEntity(
      id: 'd1',
      title: 'Gym',
      targetDate: '2026-08-25',
      createdAt: '2026-08-23T10:00:00Z',
    ));
    expect(saved.title, 'Gym');
    expect(saved.targetDate, '2026-08-25');
  });

  test('rejects empty draft title', () {
    expect(
      () => usecase(const WeeklyDraftEntity(
        id: 'd1',
        title: '',
        targetDate: '2026-08-25',
        createdAt: '2026-08-23T10:00:00Z',
      )),
      throwsA(isA<ArgumentError>()),
    );
  });
}
