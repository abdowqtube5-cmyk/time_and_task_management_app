import 'package:flutter_test/flutter_test.dart';
import 'package:hive_test/hive_test.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:time_and_task_management_app/features/task/data/datasources/hive_task_datasource.dart';
import 'package:time_and_task_management_app/features/task/data/models/task_model.dart';
import 'package:time_and_task_management_app/features/task/data/models/weekly_draft_model.dart';
import 'package:time_and_task_management_app/features/task/data/repositories/weekly_draft_repository_impl.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';

/// Repository contract test for [WeeklyDraftRepositoryImpl] (constitution-mandated).
void main() {
  late WeeklyDraftRepositoryImpl repo;

  setUp(() async {
    await setUpTestHive();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(WeeklyDraftModelAdapter());
    final tasksBox = await Hive.openBox<TaskModel>('tasks');
    final draftsBox = await Hive.openBox<WeeklyDraftModel>('weeklyDrafts');
    repo = WeeklyDraftRepositoryImpl(
      HiveTaskDatasource(tasksBox, now: () => DateTime(2026, 8, 23)),
      draftsBox,
      uuid: const Uuid(),
    );
  });
  tearDown(() async { await tearDownTestHive(); });

  WeeklyDraftEntity makeDraft({String id = 'd1', String target = '2026-08-25'}) =>
      WeeklyDraftEntity(
        id: id,
        title: 'Gym',
        targetDate: target,
        createdAt: '2026-08-23T10:00:00Z',
      );

  test('saveDraft persists a lightweight draft (FR-006)', () async {
    final saved = await repo.saveDraft(makeDraft());
    expect(saved.title, 'Gym');
    expect(saved.targetDate, '2026-08-25');
  });

  test('getWeeklyItems combines future tasks + drafts, sorted by date', () async {
    await repo.saveDraft(makeDraft(id: 'd1', target: '2026-08-25'));
    await repo.saveDraft(makeDraft(id: 'd2', target: '2026-08-26'));
    // A concrete future task.
    final tasksBox = await Hive.openBox<TaskModel>('tasks');
    await tasksBox.put(
      'fk1',
      TaskModel.fromEntity(TaskEntity(
        id: 'fk1',
        title: 'Future meeting',
        date: '2026-08-27',
        time: '11:00',
        status: TaskStatus.pending,
      )),
    );
    final items = await repo.getWeeklyItems();
    expect(items.length, 3);
    expect(items[0].draft!.targetDate, '2026-08-25');
    expect(items[2].task!.date, '2026-08-27');
  });

  test('getDraftsForDate returns only drafts for that date (FR-018 chaining)', () async {
    await repo.saveDraft(makeDraft(id: 'd1', target: '2026-08-25'));
    await repo.saveDraft(makeDraft(id: 'd2', target: '2026-08-25'));
    await repo.saveDraft(makeDraft(id: 'd3', target: '2026-08-26'));
    final drafts = await repo.getDraftsForDate('2026-08-25');
    expect(drafts.length, 2);
  });

  test('promoteDraft consumes the draft and returns a pre-seed task (FR-017)', () async {
    await repo.saveDraft(makeDraft(id: 'd1', target: '2026-08-25'));
    final seed = await repo.promoteDraft('d1');
    expect(seed.title, 'Gym');
    expect(seed.date, '2026-08-25');
    expect(seed.time, isEmpty); // filled by the user on the add screen
    expect(seed.status, TaskStatus.pending);
    final remaining = await repo.getDraftsForDate('2026-08-25');
    expect(remaining, isEmpty);
  });

  test('deleteDraft removes the draft (FR-015)', () async {
    await repo.saveDraft(makeDraft(id: 'd1'));
    await repo.deleteDraft('d1');
    final remaining = await repo.getDraftsForDate('2026-08-25');
    expect(remaining, isEmpty);
  });
}
