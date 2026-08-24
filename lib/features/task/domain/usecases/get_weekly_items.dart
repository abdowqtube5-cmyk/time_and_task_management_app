import '../repositories/weekly_draft_repository.dart';

/// Read the Weekly board items (drafts + future tasks), sorted by date
/// (FR-013). Combines both sources via the repository.
class GetWeeklyItemsUseCase {
  final WeeklyDraftRepository _repository;
  const GetWeeklyItemsUseCase(this._repository);

  Future<List<WeeklyItem>> call() => _repository.getWeeklyItems();
}
