// RetimeTaskUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Use case for updating only the time of a specific-time task (FR-019)
class RetimeTaskUseCase {
  final TaskRepository _repository;

  RetimeTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, String newTime) async {
    return _repository.retimeTask(id, newTime);
  }
}