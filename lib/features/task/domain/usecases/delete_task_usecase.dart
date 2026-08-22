// DeleteTaskUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../repositories/task_repository.dart';

/// Use case for deleting a task (weekly-only, FR-015/16)
class DeleteTaskUseCase {
  final TaskRepository _repository;

  DeleteTaskUseCase(this._repository);

  Future<void> call(String id) async {
    return _repository.deleteTask(id);
  }
}