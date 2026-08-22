// DeepWorkSession - Domain Entity (Pure Dart, Constitution Principle II)

import 'task_status.dart';

/// A deep-work session within a DeepWorkBlock.
/// Sessions have no individual time — they render inside the block.
class DeepWorkSession {
  const DeepWorkSession({
    required this.id,
    required this.title,
    this.description,
    required this.status,
  });

  /// Unique identifier (UUID)
  final String id;

  /// Session title (non-empty)
  final String title;

  /// Optional description/notes
  final String? description;

  /// Session status: pending, completed, or failed
  final TaskStatus status;

  /// Creates a copy with updated fields
  DeepWorkSession copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
  }) {
    return DeepWorkSession(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }

  /// Validates the entity fields
  bool get isValid {
    return _isValidId(id) &&
        _isNonEmpty(title) &&
        _isValidStatus(status);
  }

  /// Returns validation errors if any
  List<String> get validationErrors {
    final errors = <String>[];
    if (!_isValidId(id)) errors.add('Invalid ID');
    if (!_isNonEmpty(title)) errors.add('Title cannot be empty');
    if (!_isValidStatus(status)) errors.add('Invalid status');
    return errors;
  }

  static bool _isValidId(String id) => id.isNotEmpty;
  static bool _isNonEmpty(String value) => value.trim().isNotEmpty;
  static bool _isValidStatus(TaskStatus status) =>
      TaskStatus.values.contains(status);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeepWorkSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          status == other.status;

  @override
  int get hashCode =>
      id.hashCode ^ title.hashCode ^ description.hashCode ^ status.hashCode;

  @override
  String toString() {
    return 'DeepWorkSession(id: $id, title: $title, status: $status)';
  }
}