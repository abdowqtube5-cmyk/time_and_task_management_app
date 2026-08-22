// HiveWeeklyDraftDataSource - Data Source (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../models/weekly_draft_model.dart';

/// Hive data source for weekly drafts.
class HiveWeeklyDraftDataSource {
  static const String _boxName = 'weekly_drafts';

  late Box<WeeklyDraftModel> _box;

  /// Initializes the data source
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(WeeklyDraftModelAdapter());
    }
    _box = await Hive.openBox<WeeklyDraftModel>(_boxName);
  }

  /// Saves a draft
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft) async {
    final model = WeeklyDraftModel.fromEntity(draft);
    await _box.put(draft.id, model);
    return model.toEntity();
  }

  /// Gets all weekly items (drafts + future tasks)
  /// Note: Future tasks are fetched from TaskRepository, this only returns drafts
  Future<List<WeeklyDraftEntity>> getAllDrafts() async {
    return _box.values.map((model) => model.toEntity()).toList();
  }

  /// Gets drafts for a specific date
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date) async {
    return _box.values
        .where((model) => model.targetDate == date)
        .map((model) => model.toEntity())
        .toList();
  }

  /// Gets a draft by ID
  Future<WeeklyDraftEntity?> getDraft(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  /// Promotes a draft to a task (removes the draft)
  Future<void> promoteDraft(String draftId) async {
    await _box.delete(draftId);
  }

  /// Deletes a draft
  Future<void> deleteDraft(String id) async {
    await _box.delete(id);
  }

  /// Closes the box
  Future<void> close() async {
    await _box.close();
  }
}