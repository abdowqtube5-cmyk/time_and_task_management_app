// RescheduleTaskUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

/// Use case for rescheduling a task to a new date (date only, FR-008/09)
class RescheduleTaskUseCase {
  final TaskRepository _repository;

  RescheduleTaskUseCase(this._repository);

  Future<TaskEntity> call(String id, String newDate) async {
    return _repository.rescheduleTask(id, newDate);
  }
}