// HiveTaskDataSource - Data Source (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../models/task_model.dart';
import '../models/adapters.dart';

/// Hive data source for specific-time tasks.
/// Applies daily-isolation filter (date == today) internally per Principle VII.
class HiveTaskDataSource {
  static const String _boxName = 'tasks';

  late Box<TaskModel> _box;

  /// Initializes the data source
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(TaskStatusAdapter().typeId)) {
      Hive.registerAdapter(TaskStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    _box = await Hive.openBox<TaskModel>(_boxName);
  }

  /// Gets the today date string in YYYY-MM-DD format
  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Adds a task
  Future<TaskEntity> addTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(task);
    await _box.put(task.id, model);
    return model.toEntity();
  }

  /// Gets all tasks for today (applies date == today filter)
  Future<List<TaskEntity>> getTodayTasks() async {
    final today = _today();
    return _box.values
        .where((model) => model.date == today)
        .map((model) => model.toEntity())
        .toList();
  }

  /// Gets all tasks for a specific date
  Future<List<TaskEntity>> getTasksByDate(String date) async {
    return _box.values
        .where((model) => model.date == date)
        .map((model) => model.toEntity())
        .toList();
  }

  /// Gets a task by ID
  Future<TaskEntity?> getTask(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  /// Reschedules a task to a new date (date only)
  Future<TaskEntity> rescheduleTask(String id, String newDate) async {
    final model = _box.get(id);
    if (model == null) throw StateError('Task not found: $id');

    final updated = TaskModel(
      id: model.id,
      title: model.title,
      description: model.description,
      date: newDate,
      time: model.time,
      status: model.status,
    );
    await _box.put(id, updated);
    return updated.toEntity();
  }

  /// Updates only the time of a specific-time task
  Future<TaskEntity> retimeTask(String id, String newTime) async {
    final model = _box.get(id);
    if (model == null) throw StateError('Task not found: $id');

    final updated = TaskModel(
      id: model.id,
      title: model.title,
      description: model.description,
      date: model.date,
      time: newTime,
      status: model.status,
    );
    await _box.put(id, updated);
    return updated.toEntity();
  }

  /// Completes or fails a task
  Future<TaskEntity> completeTask(String id, TaskStatus status) async {
    final model = _box.get(id);
    if (model == null) throw StateError('Task not found: $id');

    final updated = TaskModel(
      id: model.id,
      title: model.title,
      description: model.description,
      date: model.date,
      time: model.time,
      status: status,
    );
    await _box.put(id, updated);
    return updated.toEntity();
  }

  /// Deletes a task
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  /// Gets all tasks (for Weekly view - future tasks)
  Future<List<TaskEntity>> getFutureTasks() async {
    final today = _today();
    return _box.values
        .where((model) => model.date.compareTo(today) >= 0)
        .map((model) => model.toEntity())
        .toList();
  }

  /// Closes the box
  Future<void> close() async {
    await _box.close();
  }
}