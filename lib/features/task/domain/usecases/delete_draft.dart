import '../repositories/weekly_draft_repository.dart';

/// Delete a weekly draft (weekly-only, FR-015).
class DeleteDraftUseCase {
  final WeeklyDraftRepository _repository;
  const DeleteDraftUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteDraft(id);
}
