// WeeklyDraftEntity - Domain Entity (Pure Dart, Constitution Principle II)

/// Lightweight scheduled draft for a future day (not yet promoted).
class WeeklyDraftEntity {
  const WeeklyDraftEntity({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.createdAt,
  });

  /// Unique identifier (UUID)
  final String id;

  /// Draft title (non-empty)
  final String title;

  /// Target date in YYYY-MM-DD format (future day)
  final String targetDate;

  /// Creation timestamp in ISO-8601 format
  final String createdAt;

  /// Creates a copy with updated fields
  WeeklyDraftEntity copyWith({
    String? id,
    String? title,
    String? targetDate,
    String? createdAt,
  }) {
    return WeeklyDraftEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Validates the entity fields
  bool get isValid {
    return _isValidId(id) &&
        _isNonEmpty(title) &&
        _isValidDate(targetDate) &&
        _isFutureDate(targetDate) &&
        _isValidISO8601(createdAt);
  }

  /// Returns validation errors if any
  List<String> get validationErrors {
    final errors = <String>[];
    if (!_isValidId(id)) errors.add('Invalid ID');
    if (!_isNonEmpty(title)) errors.add('Title cannot be empty');
    if (!_isValidDate(targetDate)) errors.add('Target date must be in YYYY-MM-DD format');
    if (!_isFutureDate(targetDate)) errors.add('Target date must be in the future');
    if (!_isValidISO8601(createdAt)) errors.add('Created at must be valid ISO-8601');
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

  static bool _isFutureDate(String date) {
    try {
      final target = DateTime.parse(date);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return target.isAfter(today);
    } catch (_) {
      return false;
    }
  }

  static bool _isValidISO8601(String value) {
    try {
      DateTime.parse(value);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyDraftEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          targetDate == other.targetDate &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^ title.hashCode ^ targetDate.hashCode ^ createdAt.hashCode;

  @override
  String toString() {
    return 'WeeklyDraftEntity(id: $id, title: $title, targetDate: $targetDate)';
  }
}