import 'package:hive/hive.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

part 'task_model.g.dart';

/// Hive-bound persistence model for [TaskEntity].
///
/// Maps 1:1 to the constitution `Task` schema. [TaskStatus] is stored as its
/// int index ([statusIndex]) so the pure-Dart domain layer stays free of any
/// Hive annotation (Principle II). typeId 0.
@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String date; // YYYY-MM-DD

  @HiveField(4)
  String time; // HH:mm

  @HiveField(5)
  int statusIndex; // TaskStatus index

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.time,
    required this.statusIndex,
  });

  TaskStatus get status => TaskStatus.values[statusIndex];

  set status(TaskStatus value) => statusIndex = value.index;

  TaskEntity toEntity() => TaskEntity(
        id: id,
        title: title,
        description: description,
        date: date,
        time: time,
        status: status,
      );

  factory TaskModel.fromEntity(TaskEntity entity) => TaskModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        date: entity.date,
        time: entity.time,
        statusIndex: entity.status.index,
      );

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? date,
    String? time,
    TaskStatus? status,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      statusIndex: (status ?? this.status).index,
    );
  }
}
