import 'package:uuid/uuid.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/hive_task_datasource.dart';
import '../models/task_model.dart';

/// Hive implementation of [TaskRepository].
class TaskRepositoryImpl implements TaskRepository {
  final HiveTaskDatasource _datasource;
  final Uuid _uuid;

  TaskRepositoryImpl(this._datasource, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  @override
  Future<TaskEntity> addTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(
      task.copyWith(id: task.id.isEmpty ? _uuid.v4() : task.id),
    );
    await _datasource.put(model);
    return model.toEntity();
  }

  @override
  Future<List<TaskEntity>> getTodayTasks() async =>
      _datasource.getToday().toEntities();

  @override
  Future<List<TaskEntity>> getTasksByDate(String date) async =>
      _datasource.getByDate(date).toEntities();

  @override
  Future<TaskEntity> rescheduleTask(String id, String newDate) async {
    _assertNotPast(newDate);
    final model = _require(id);
    // FR-009: ONLY the date changes; title/description/time/status preserved.
    final updated = model.copyWith(date: newDate);
    await _datasource.update(updated);
    return updated.toEntity();
  }

  @override
  Future<TaskEntity> retimeTask(String id, String newTime) async {
    final model = _require(id);
    // FR-019: ONLY the time changes; all other attributes preserved.
    final updated = model.copyWith(time: newTime);
    await _datasource.update(updated);
    return updated.toEntity();
  }

  @override
  Future<TaskEntity> completeTask(String id, TaskStatus status) async {
    if (status == TaskStatus.pending) {
      throw ArgumentError('completeTask requires completed or failed, not pending');
    }
    final model = _require(id);
    final updated = model.copyWith(status: status);
    await _datasource.update(updated);
    return updated.toEntity();
  }

  @override
  Future<void> deleteTask(String id) async {
    await _datasource.delete(id);
  }

  TaskModel _require(String id) {
    final model = _datasource.getById(id);
    if (model == null) throw StateError('Task not found: $id');
    return model;
  }

  void _assertNotPast(String date) {
    final today = _datasource.todayKey;
    if (date.compareTo(today) < 0) {
      throw ArgumentError('Cannot reschedule to a past day: $date');
    }
  }
}
