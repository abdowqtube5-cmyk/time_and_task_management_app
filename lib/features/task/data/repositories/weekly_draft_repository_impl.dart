// WeeklyDraftRepositoryImpl - Repository Implementation (Constitution Principle VII)

import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../datasources/hive_weekly_draft_datasource.dart';

/// Implementation of WeeklyDraftRepository using Hive data source
class WeeklyDraftRepositoryImpl implements WeeklyDraftRepository {
  final HiveWeeklyDraftDataSource _dataSource;

  WeeklyDraftRepositoryImpl(this._dataSource);

  @override
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft) {
    return _dataSource.saveDraft(draft);
  }

  @override
  Future<List<dynamic>> getWeeklyItems() async {
    // Returns both drafts and future tasks combined
    // Note: Future tasks would come from TaskRepository
    // This is a simplified implementation returning only drafts
    final drafts = await _dataSource.getAllDrafts();
    return drafts;
  }

  @override
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date) {
    return _dataSource.getDraftsForDate(date);
  }

  @override
  Future<TaskEntity> promoteDraft(String draftId) async {
    final draft = await _dataSource.getDraft(draftId);
    if (draft == null) throw StateError('Draft not found: $draftId');

    // The actual task creation is handled by the UseCase
    // This just removes the draft
    await _dataSource.promoteDraft(draftId);
    
    // Return a minimal task entity - the UseCase will create the full task
    return TaskEntity(
      id: draft.id,
      title: draft.title,
      description: null,
      date: draft.targetDate,
      time: '00:00', // Will be set by user during promotion
      status: TaskStatus.pending,
    );
  }

  @override
  Future<void> deleteDraft(String id) {
    return _dataSource.deleteDraft(id);
  }
}