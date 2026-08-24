import '../entities/task_entity.dart';
import '../entities/task_status.dart';

/// Domain contract for task persistence (data-model.md).
///
/// Pure-Dart interface — the Data layer implements it over Hive. All methods
/// operate on the full [TaskEntity]; partial updates are expressed as dedicated
/// methods so immutability rules (FR-009, FR-019, FR-020) are encoded in the API.
abstract class TaskRepository {
  /// Create a task. [TaskEntity.status] MUST be [TaskStatus.pending] (FR-001).
  Future<TaskEntity> addTask(TaskEntity task);

  /// Read tasks for the current day. The Data layer MUST apply the internal
  /// daily-isolation filter `date == today` so no other day leaks in (FR-003).
  Future<List<TaskEntity>> getTodayTasks();

  /// Read tasks for an explicit day (used by Weekly reschedule pre-checks).
  Future<List<TaskEntity>> getTasksByDate(String date);

  /// Reschedule: change ONLY the [date] to [newDate] (FR-008/FR-009).
  /// Implementations MUST reject a [newDate] in the past (FR-011).
  Future<TaskEntity> rescheduleTask(String id, String newDate);

  /// Intra-day re-time: change ONLY the [time] (FR-019).
  Future<TaskEntity> retimeTask(String id, String newTime);

  /// Record completion/failure via explicit confirmation (FR-007). [status] MUST
  /// be [TaskStatus.completed] or [TaskStatus.failed]; [TaskStatus.pending] is
  /// not a valid terminal state here.
  Future<TaskEntity> completeTask(String id, TaskStatus status);

  /// Delete a task. Allowed only from the Weekly view (FR-015/FR-016).
  Future<void> deleteTask(String id);
}
