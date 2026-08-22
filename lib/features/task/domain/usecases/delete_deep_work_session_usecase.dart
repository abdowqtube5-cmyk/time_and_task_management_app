// DeleteDeepWorkSessionUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../repositories/deep_work_schedule_repository.dart';

/// Use case for deleting a deep-work session (weekly-only, FR-015/16)
class DeleteDeepWorkSessionUseCase {
  final DeepWorkScheduleRepository _repository;

  DeleteDeepWorkSessionUseCase(this._repository);

  Future<void> call(String sessionId) async {
    return _repository.deleteSession(sessionId);
  }
}