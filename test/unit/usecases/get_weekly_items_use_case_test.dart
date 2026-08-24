import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/models/weekly_draft_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/task_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/weekly_draft_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_weekly_items.dart';

void main() {
  late GetWeeklyItemsUseCase usecase;
  late TaskRepositoryImpl taskRepo;
  late WeeklyDraftRepositoryImpl draftRepo;

  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WeeklyDraftModelAdapter());
    final tasksBox = await Hive.openBox<TaskModel>('tasks');
    final draftsBox = await Hive.openBox<WeeklyDraftModel>('weeklyDrafts');
    final ds = HiveTaskDatasource(tasksBox, now: () => DateTime(2026, 8, 23));
    taskRepo = TaskRepositoryImpl(ds, uuid: const Uuid());
    draftRepo = WeeklyDraftRepositoryImpl(ds, draftsBox, uuid: const Uuid());
    usecase = GetWeeklyItemsUseCase(draftRepo);
  });
  tearDown(() async { await tearDownTestHive(); });

  test('combines future tasks + drafts sorted by date (FR-13)', () async {
    await draftRepo.saveDraft(WeeklyDraftEntity(id: 'd1', title: 'Gym', targetDate: '2026-08-25', createdAt: '2026-08-23T10:00:00Z'));
    await taskRepo.addTask(TaskEntity(id: 'fk', title: 'Meeting', date: '2026-08-27', time: '11:00', status: TaskStatus.pending));
    final items = await usecase();
    expect(items.length, 2);
    expect(items[0].draft!.targetDate, '2026-08-25');
    expect(items[1].task!.date, '2026-08-27');
  });
}
