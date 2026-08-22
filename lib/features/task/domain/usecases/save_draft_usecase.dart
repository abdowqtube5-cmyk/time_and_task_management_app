// SaveDraftUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/weekly_draft_entity.dart';
import '../repositories/weekly_draft_repository.dart';

/// Use case for saving a weekly draft
class SaveDraftUseCase {
  final WeeklyDraftRepository _repository;

  SaveDraftUseCase(this._repository);

  Future<WeeklyDraftEntity> call({
    required String title,
    required String targetDate,
  }) async {
    final now = DateTime.now().toIso8601String();
    final draft = WeeklyDraftEntity(
      id: _generateId(),
      title: title,
      targetDate: targetDate,
      createdAt: now,
    );
    return _repository.saveDraft(draft);
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           (DateTime.now().microsecondsSinceEpoch % 1000).toString().padLeft(3, '0');
  }
}