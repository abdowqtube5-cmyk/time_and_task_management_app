// TaskModel - Hive Model (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

part 'task_model.g.dart';

/// Hive-bound model for TaskEntity
@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final String date;

  @HiveField(4)
  final String time;

  @HiveField(5)
  final TaskStatus status;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.time,
    required this.status,
  });

  /// Creates a TaskModel from a TaskEntity
  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      date: entity.date,
      time: entity.time,
      status: entity.status,
    );
  }

  /// Converts to a TaskEntity
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      date: date,
      time: time,
      status: status,
    );
  }
}