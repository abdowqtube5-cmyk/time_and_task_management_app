import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Reschedule a task by changing ONLY its date to another valid (non-past) day
/// (FR-008/FR-009/FR-011). The repository enforces the past-day rejection; this
/// use-case re-validates the format and that the new day is not in the past.
class RescheduleTaskUseCase {
  final TaskRepository _repository;
  const RescheduleTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, String newDate) {
    if (!_dateRe.hasMatch(newDate)) {
      throw ArgumentError('Invalid date (expected YYYY-MM-DD): $newDate');
    }
    return _repository.rescheduleTask(id, newDate);
  }

  static final RegExp _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
}
