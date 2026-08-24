import 'package:hive/hive.dart';

import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';

/// Low-level Hive access for tasks. Encapsulates the daily-isolation filter so
/// the rest of the Data layer and Domain never see another day's rows
/// (Principle VII, FR-003). Historical rows are retained for the future
/// Statistics feature but are excluded from Today reads.
class HiveTaskDatasource {
  final Box<TaskModel> box;

  /// Injectable clock so tests can pin "today". Defaults to [DateTime.now].
  final DateTime Function() now;

  HiveTaskDatasource(this.box, {this.now = DateTime.now});

  /// Today's date as `YYYY-MM-DD` (local time).
  String get todayKey {
    final d = now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<TaskModel> put(TaskModel model) async {
    await box.put(model.id, model);
    return model;
  }

  /// Daily-isolation read: only rows whose [TaskModel.date] equals today.
  List<TaskModel> getToday() =>
      box.values.where((m) => m.date == todayKey).toList();

  List<TaskModel> getByDate(String date) =>
      box.values.where((m) => m.date == date).toList();

  TaskModel? getById(String id) => box.get(id);

  Future<TaskModel> update(TaskModel model) async {
    // Use box.put rather than model.save(): callers build updated models via
    // copyWith(), which yields a detached instance not attached to the box.
    await box.put(model.id, model);
    return model;
  }

  Future<void> delete(String id) async {
    await box.delete(id);
  }

  /// All rows (used by Weekly board + Statistics later), unfiltered.
  List<TaskModel> getAll() => box.values.toList();
}

/// Helper to convert a [TaskModel] list to [TaskEntity] list.
extension TaskModelListX on List<TaskModel> {
  List<TaskEntity> toEntities() => map((m) => m.toEntity()).toList();
}
