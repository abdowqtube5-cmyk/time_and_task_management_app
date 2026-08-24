import '../entities/weekly_draft_entity.dart';
import '../repositories/weekly_draft_repository.dart';

/// Save a lightweight scheduled draft for a future day (FR-006).
class SaveDraftUseCase {
  final WeeklyDraftRepository _repository;
  const SaveDraftUseCase(this._repository);

  Future<WeeklyDraftEntity> call(WeeklyDraftEntity draft) {
    if (draft.title.trim().isEmpty) {
      throw ArgumentError('Draft title must not be empty');
    }
    if (!_dateRe.hasMatch(draft.targetDate)) {
      throw ArgumentError('Invalid targetDate (expected YYYY-MM-DD): ${draft.targetDate}');
    }
    return _repository.saveDraft(draft);
  }

  static final RegExp _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
}
