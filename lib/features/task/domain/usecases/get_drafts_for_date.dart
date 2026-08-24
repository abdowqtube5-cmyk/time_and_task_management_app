import '../entities/weekly_draft_entity.dart';
import '../repositories/weekly_draft_repository.dart';

/// Drafts scheduled for a given date — drives FR-018 sequential chaining during
/// promotion (only the first draft prompts; remaining drafts are filled in turn).
class GetDraftsForDateUseCase {
  final WeeklyDraftRepository _repository;
  const GetDraftsForDateUseCase(this._repository);

  Future<List<WeeklyDraftEntity>> call(String date) => _repository.getDraftsForDate(date);
}
