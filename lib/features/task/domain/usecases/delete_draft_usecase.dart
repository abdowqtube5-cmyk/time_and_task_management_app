// DeleteDraftUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../repositories/weekly_draft_repository.dart';

/// Use case for deleting a draft
class DeleteDraftUseCase {
  final WeeklyDraftRepository _repository;

  DeleteDraftUseCase(this._repository);

  Future<void> call(String id) async {
    return _repository.deleteDraft(id);
  }
}