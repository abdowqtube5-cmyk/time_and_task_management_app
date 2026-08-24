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
import 'package:time_and_task_management_app/features/task/domain/usecases/delete_draft.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/delete_task.dart';

void main() {
  late DeleteTaskUseCase deleteTask;
  late DeleteDraftUseCase deleteDraft;
  late TaskRepositoryImpl taskRepo;
  late WeeklyDraftRepositoryImpl draftRepo;

  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WeeklyDraftModelAdapter());
    final tasksBox = await Hive.openBox<TaskModel>('tasks');
    final draftsBox = await Hive.openBox<WeeklyDraftModel>('weeklyDrafts');
    final ds = HiveTaskDatasource(tasksBox);
    taskRepo = TaskRepositoryImpl(ds, uuid: const Uuid());
    draftRepo = WeeklyDraftRepositoryImpl(ds, draftsBox, uuid: const Uuid());
    deleteTask = DeleteTaskUseCase(taskRepo);
    deleteDraft = DeleteDraftUseCase(draftRepo);
  });
  tearDown(() async { await tearDownTestHive(); });

  test('deletes a task (weekly-only, FR-15/16)', () async {
    await taskRepo.addTask(TaskEntity(id: 'a', title: 'x', date: '2026-08-25', time: '09:00', status: TaskStatus.pending));
    await deleteTask('a');
    final remaining = await taskRepo.getTasksByDate('2026-08-25');
    expect(remaining, isEmpty);
  });

  test('deletes a draft (FR-15)', () async {
    await draftRepo.saveDraft(WeeklyDraftEntity(id: 'd1', title: 'Gym', targetDate: '2026-08-25', createdAt: '2026-08-23T10:00:00Z'));
    await deleteDraft('d1');
    expect(await draftRepo.getDraftsForDate('2026-08-25'), isEmpty);
  });
}
