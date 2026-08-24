import '../repositories/task_repository.dart';

/// Delete a task. Allowed only from the Weekly view (FR-015/FR-016); the UI
/// forbids invoking this from the Today view.
class DeleteTaskUseCase {
  final TaskRepository _repository;
  const DeleteTaskUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteTask(id);
}
