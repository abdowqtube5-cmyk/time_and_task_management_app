import '../entities/task_entity.dart';
import '../entities/weekly_draft_entity.dart';

/// A scheduled item shown on the Weekly board: either a future [TaskEntity] or a
/// not-yet-promoted [WeeklyDraftEntity].
class WeeklyItem {
  final TaskEntity? task; // a concrete future task
  final WeeklyDraftEntity? draft; // a draft awaiting promotion (FR-017)

  const WeeklyItem({this.task, this.draft})
      : assert(task != null || draft != null,
            'WeeklyItem must carry either a task or a draft');

  bool get isDraft => draft != null;
}

/// Domain contract for weekly drafts + the weekly board (data-model.md).
///
/// Pure-Dart interface implemented over Hive in the Data layer.
abstract class WeeklyDraftRepository {
  /// Persist a lightweight scheduled draft (FR-006).
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft);

  /// The Weekly board: drafts + future tasks (date >= today). Combines both
  /// sources so the UI renders one ordered list (FR-013).
  Future<List<WeeklyItem>> getWeeklyItems();

  /// Drafts whose [targetDate] equals [date] — drives FR-018 sequential chaining.
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date);

  /// Fetch a single draft (used to pre-seed the promotion task-add screen).
  Future<WeeklyDraftEntity?> getDraft(String id);

  /// Consume a draft and return a transient pre-seed [TaskEntity] for [targetDate]
  /// with empty [time] (the user fills time + type on the add screen, FR-017).
  /// NOTE: this does NOT persist the task; persistence happens via AddTaskUseCase
  /// once the user fills the details.
  Future<TaskEntity> promoteDraft(String id);

  /// Delete a draft (weekly-only, FR-015).
  Future<void> deleteDraft(String id);
}
