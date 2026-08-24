import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../datasources/hive_task_datasource.dart';
import '../models/weekly_draft_model.dart';

/// Hive implementation of [WeeklyDraftRepository].
class WeeklyDraftRepositoryImpl implements WeeklyDraftRepository {
  final HiveTaskDatasource _taskDatasource;
  final Box<WeeklyDraftModel> _draftBox;
  final Uuid _uuid;

  WeeklyDraftRepositoryImpl(
    this._taskDatasource,
    this._draftBox, {
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft) async {
    final model = WeeklyDraftModel.fromEntity(
      draft.copyWith(id: draft.id.isEmpty ? _uuid.v4() : draft.id),
    );
    await _draftBox.put(model.id, model);
    return model.toEntity();
  }

  @override
  Future<List<WeeklyItem>> getWeeklyItems() async {
    final today = _taskDatasource.todayKey;
    final items = <WeeklyItem>[];

    // Future tasks (date >= today) become concrete weekly items.
    for (final m in _taskDatasource.getAll()) {
      if (m.date.compareTo(today) >= 0) {
        items.add(WeeklyItem(task: m.toEntity()));
      }
    }
    // Drafts (not yet promoted).
    for (final m in _draftBox.values) {
      items.add(WeeklyItem(draft: m.toEntity()));
    }

    items.sort((a, b) {
      final da = a.task?.date ?? a.draft!.targetDate;
      final db = b.task?.date ?? b.draft!.targetDate;
      final c = da.compareTo(db);
      if (c != 0) return c;
      return (a.task?.time ?? '').compareTo(b.task?.time ?? '');
    });
    return items;
  }

  @override
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date) async =>
      _draftBox.values
          .where((m) => m.targetDate == date)
          .map((m) => m.toEntity())
          .toList();

  @override
  Future<WeeklyDraftEntity?> getDraft(String id) async =>
      _draftBox.get(id)?.toEntity();

  @override
  Future<TaskEntity> promoteDraft(String id) async {
    final model = _draftBox.get(id);
    if (model == null) throw StateError('Draft not found: $id');
    final seed = TaskEntity(
      id: _uuid.v4(),
      title: model.title,
      date: model.targetDate,
      time: '', // filled by the user on the task-add screen (FR-017)
      status: TaskStatus.pending,
    );
    // Consume the draft; persistence of the real Task happens via AddTaskUseCase.
    await _draftBox.delete(id);
    return seed;
  }

  @override
  Future<void> deleteDraft(String id) async {
    await _draftBox.delete(id);
  }
}
