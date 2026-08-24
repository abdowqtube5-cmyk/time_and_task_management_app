import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Read today's tasks. The repository applies the daily-isolation filter
/// internally (FR-003, Principle VII).
class GetTodayTasksUseCase {
  final TaskRepository _repository;
  const GetTodayTasksUseCase(this._repository);

  Future<List<TaskEntity>> call() => _repository.getTodayTasks();
}
