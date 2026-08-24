import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Change ONLY a specific-time task's scheduled time by re-dragging it to another
/// hour on the Today timeline (FR-019). All other attributes are preserved.
class RetimeTaskUseCase {
  final TaskRepository _repository;
  const RetimeTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, String newTime) {
    if (!_timeRe.hasMatch(newTime)) {
      throw ArgumentError('Invalid time (expected HH:mm): $newTime');
    }
    return _repository.retimeTask(id, newTime);
  }

  static final RegExp _timeRe = RegExp(r'^\d{2}:\d{2}$');
}
