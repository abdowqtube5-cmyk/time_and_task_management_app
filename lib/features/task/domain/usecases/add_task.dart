import '../entities/task_entity.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Add a task for today (deep-work or specific time) or as a concrete future
/// task. Encodes the creation invariants (FR-001, FR-020): non-empty title,
/// valid `YYYY-MM-DD` date and `HH:mm` time, and a `pending` status.
class AddTaskUseCase {
  final TaskRepository _repository;
  const AddTaskUseCase(this._repository);

  Future<TaskEntity> call(TaskEntity task) {
    _validate(task);
    return _repository.addTask(task);
  }

  void _validate(TaskEntity t) {
    if (t.title.trim().isEmpty) {
      throw ArgumentError('Task title must not be empty');
    }
    if (!_dateRe.hasMatch(t.date)) {
      throw ArgumentError('Invalid date (expected YYYY-MM-DD): ${t.date}');
    }
    if (!_timeRe.hasMatch(t.time)) {
      throw ArgumentError('Invalid time (expected HH:mm): ${t.time}');
    }
    if (t.status != TaskStatus.pending) {
      throw ArgumentError('A newly created task must have status pending');
    }
  }

  static final RegExp _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final RegExp _timeRe = RegExp(r'^\d{2}:\d{2}$');
}
