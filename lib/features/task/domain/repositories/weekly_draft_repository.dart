// WeeklyDraftRepository - Domain Repository Interface (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../entities/weekly_draft_entity.dart';

/// Abstract contract for weekly draft persistence and retrieval.
/// Implementation lives in the Data layer.
abstract class WeeklyDraftRepository {
  /// Saves a new weekly draft and returns the created draft
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft);

  /// Gets all weekly items (drafts + future tasks) for the Weekly view
  Future<List<dynamic>> getWeeklyItems();

  /// Gets all drafts for a specific date (for FR-018 chaining)
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date);

  /// Promotes a draft to a task (draft -> task, FR-017)
  /// Returns the created task and removes the draft
  Future<TaskEntity> promoteDraft(String draftId);

  /// Deletes a draft
  Future<void> deleteDraft(String id);
}