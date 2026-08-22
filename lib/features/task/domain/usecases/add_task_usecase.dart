// AddTaskUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../entities/task_entity.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Use case for adding a task for today
class AddTaskUseCase {
  final TaskRepository _repository;

  AddTaskUseCase(this._repository);

  Future<TaskEntity> call({
    required String title,
    String? description,
    required String date,
    required String time,
    TaskStatus status = TaskStatus.pending,
  }) async {
    final task = TaskEntity(
      id: _generateId(),
      title: title,
      description: description,
      date: date,
      time: time,
      status: status,
    );
    return _repository.addTask(task);
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           (DateTime.now().microsecondsSinceEpoch % 1000).toString().padLeft(3, '0');
  }
}