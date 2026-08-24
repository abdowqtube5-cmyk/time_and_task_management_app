import '../entities/task_entity.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Record a task's outcome via explicit user confirmation (FR-007): it becomes
/// [TaskStatus.completed] or [TaskStatus.failed]. A `pending` terminal state is
/// rejected — completion is always an explicit decision.
class CompleteTaskUseCase {
  final TaskRepository _repository;
  const CompleteTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, TaskStatus status) {
    if (status == TaskStatus.pending) {
      throw ArgumentError('completeTask requires completed or failed, not pending');
    }
    return _repository.completeTask(id, status);
  }
}
