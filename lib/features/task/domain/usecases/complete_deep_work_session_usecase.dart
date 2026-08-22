// CompleteDeepWorkSessionUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/deep_work_block_entity.dart';
import '../entities/task_status.dart';
import '../repositories/deep_work_schedule_repository.dart';

/// Use case for completing or failing a deep-work session
class CompleteDeepWorkSessionUseCase {
  final DeepWorkScheduleRepository _repository;

  CompleteDeepWorkSessionUseCase(this._repository);

  Future<DeepWorkBlockEntity> call(String sessionId, TaskStatus status) async {
    return _repository.completeSession(sessionId, status);
  }
}