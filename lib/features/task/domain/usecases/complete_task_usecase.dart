// CompleteTaskUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Use case for completing or failing a task
class CompleteTaskUseCase {
  final TaskRepository _repository;

  CompleteTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, TaskStatus status) async {
    return _repository.completeTask(id, status);
  }
}