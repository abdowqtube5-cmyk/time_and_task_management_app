// TaskStatus enum - Domain Entity (Pure Dart, Constitution Principle II)

enum TaskStatus {
  pending,
  completed,
  failed;

  /// Creates a TaskStatus from a string value
  static TaskStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return TaskStatus.pending;
      case 'completed':
        return TaskStatus.completed;
      case 'failed':
        return TaskStatus.failed;
      default:
        throw ArgumentError('Invalid TaskStatus value: $value');
    }
  }

  /// Returns the string representation for storage
  String get value => name;

  /// Returns the display name for UI
  String get displayName {
    switch (this) {
      case TaskStatus.pending:
        return 'قيد الانتظار';
      case TaskStatus.completed:
        return 'مكتمل';
      case TaskStatus.failed:
        return 'فاشل';
    }
  }

  /// Returns the color associated with this status
  int get colorValue {
    switch (this) {
      case TaskStatus.pending:
        return 0xFF2196F3; // Blue
      case TaskStatus.completed:
        return 0xFF4CAF50; // Green
      case TaskStatus.failed:
        return 0xFFF44336; // Red
    }
  }
}