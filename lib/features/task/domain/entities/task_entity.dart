import 'task_status.dart';

/// A single unit of planned work.
///
/// Mirrors the constitution `Task` schema 1:1 (data-model.md). The [date] field
/// is the daily-isolation key: only tasks whose `date == today` appear in the
/// Today view. After creation the task is immutable except for its [status]
/// (completed/failed) and its [time] (intra-day re-drag, FR-019); title,
/// description, and deep-work/specific-time type never change (FR-020).
class TaskEntity {
  final String id;
  final String title;
  final String? description;
  final String date; // YYYY-MM-DD — daily-isolation key
  final String time; // HH:mm — scheduled / notification time
  final TaskStatus status;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.time,
    required this.status,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? date,
    String? time,
    TaskStatus? status,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskEntity &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.date == date &&
          other.time == time &&
          other.status == status;

  @override
  int get hashCode =>
      Object.hash(id, title, description, date, time, status);
}
