// TaskEntity - Domain Entity (Pure Dart, Constitution Principle II)

import 'task_status.dart';

/// The full task record. Mirrors the constitution Task schema 1:1.
class TaskEntity {
  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.time,
    required this.status,
  });

  /// Unique identifier (UUID)
  final String id;

  /// Task title (non-empty)
  final String title;

  /// Optional description/notes
  final String? description;

  /// Date in YYYY-MM-DD format (daily-isolation key)
  final String date;

  /// Time in HH:mm format (scheduled/notification time)
  final String time;

  /// Task status: pending, completed, or failed
  final TaskStatus status;

  /// Creates a copy with updated fields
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

  /// Validates the entity fields
  bool get isValid {
    return _isValidId(id) &&
        _isNonEmpty(title) &&
        _isValidDate(date) &&
        _isValidTime(time) &&
        _isValidStatus(status);
  }

  /// Returns validation errors if any
  List<String> get validationErrors {
    final errors = <String>[];
    if (!_isValidId(id)) errors.add('Invalid ID');
    if (!_isNonEmpty(title)) errors.add('Title cannot be empty');
    if (!_isValidDate(date)) errors.add('Date must be in YYYY-MM-DD format');
    if (!_isValidTime(time)) errors.add('Time must be in HH:mm format');
    if (!_isValidStatus(status)) errors.add('Invalid status');
    return errors;
  }

  static bool _isValidId(String id) => id.isNotEmpty;
  static bool _isNonEmpty(String value) => value.trim().isNotEmpty;
  static bool _isValidDate(String date) {
    final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!regex.hasMatch(date)) return false;
    try {
      DateTime.parse(date);
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool _isValidTime(String time) {
    final regex = RegExp(r'^\d{2}:\d{2}$');
    if (!regex.hasMatch(time)) return false;
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    return hour != null &&
        minute != null &&
        hour >= 0 &&
        hour <= 23 &&
        minute >= 0 &&
        minute <= 59;
  }

  static bool _isValidStatus(TaskStatus status) =>
      TaskStatus.values.contains(status);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          date == other.date &&
          time == other.time &&
          status == other.status;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      date.hashCode ^
      time.hashCode ^
      status.hashCode;

  @override
  String toString() {
    return 'TaskEntity(id: $id, title: $title, date: $date, time: $time, status: $status)';
  }
}