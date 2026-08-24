import '../entities/weekly_draft_entity.dart';
import '../repositories/weekly_draft_repository.dart';

/// Fetch a single weekly draft (used to pre-seed the promotion task-add screen,
/// FR-017).
class GetDraftUseCase {
  final WeeklyDraftRepository _repository;
  const GetDraftUseCase(this._repository);

  Future<WeeklyDraftEntity?> call(String id) => _repository.getDraft(id);
}
