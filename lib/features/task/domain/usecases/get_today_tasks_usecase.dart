// GetTodayTasksUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Use case for getting today's tasks (applies date == today filter)
class GetTodayTasksUseCase {
  final TaskRepository _repository;

  GetTodayTasksUseCase(this._repository);

  Future<List<TaskEntity>> call() async {
    return _repository.getTodayTasks();
  }
}