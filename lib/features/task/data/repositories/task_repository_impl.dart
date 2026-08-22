// TaskRepositoryImpl - Repository Implementation (Constitution Principle VII)

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/hive_task_datasource.dart';

/// Implementation of TaskRepository using Hive data source
class TaskRepositoryImpl implements TaskRepository {
  final HiveTaskDataSource _dataSource;

  TaskRepositoryImpl(this._dataSource);

  @override
  Future<TaskEntity> addTask(TaskEntity task) {
    return _dataSource.addTask(task);
  }

  @override
  Future<List<TaskEntity>> getTodayTasks() {
    return _dataSource.getTodayTasks();
  }

  @override
  Future<List<TaskEntity>> getTasksByDate(String date) {
    return _dataSource.getTasksByDate(date);
  }

  @override
  Future<TaskEntity> rescheduleTask(String id, String newDate) {
    return _dataSource.rescheduleTask(id, newDate);
  }

  @override
  Future<TaskEntity> retimeTask(String id, String newTime) {
    return _dataSource.retimeTask(id, newTime);
  }

  @override
  Future<TaskEntity> completeTask(String id, TaskStatus status) {
    return _dataSource.completeTask(id, status);
  }

  @override
  Future<void> deleteTask(String id) {
    return _dataSource.deleteTask(id);
  }

  @override
  Future<List<TaskEntity>> getFutureTasks() {
    return _dataSource.getFutureTasks();
  }
}