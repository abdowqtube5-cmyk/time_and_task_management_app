// TaskRepository - Domain Repository Interface (Pure Dart, Constitution Principle II)

import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

import '../entities/task_entity.dart';

/// Abstract contract for task persistence and retrieval.
/// Implementation lives in the Data layer.
abstract class TaskRepository {
  /// Adds a new task and returns the created task
  Future<TaskEntity> addTask(TaskEntity task);

  /// Gets all tasks for today (applies date == today filter internally)
  Future<List<TaskEntity>> getTodayTasks();

  /// Gets all tasks for a specific date
  Future<List<TaskEntity>> getTasksByDate(String date);

  /// Reschedules a task to a new date (date only, FR-008/09)
  Future<TaskEntity> rescheduleTask(String id, String newDate);

  /// Updates only the time of a specific-time task (FR-019)
  Future<TaskEntity> retimeTask(String id, String newTime);

  /// Completes or fails a task (FR-007)
  Future<TaskEntity> completeTask(String id, TaskStatus status);

  /// Deletes a task (weekly-only, FR-015/16)
  Future<void> deleteTask(String id);

  /// Gets all future tasks (date >= today) for Weekly view
  Future<List<TaskEntity>> getFutureTasks();
}