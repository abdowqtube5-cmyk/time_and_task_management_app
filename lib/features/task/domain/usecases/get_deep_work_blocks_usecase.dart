// GetDeepWorkBlocksUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/deep_work_block_entity.dart';
import '../repositories/deep_work_schedule_repository.dart';

/// Use case for getting deep-work blocks for a date (applies date == today filter)
class GetDeepWorkBlocksUseCase {
  final DeepWorkScheduleRepository _repository;

  GetDeepWorkBlocksUseCase(this._repository);

  Future<List<DeepWorkBlockEntity>> call(String date) async {
    return _repository.getBlocksForDate(date);
  }
}