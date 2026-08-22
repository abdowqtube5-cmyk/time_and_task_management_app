// DeepWorkBlockEntity - Domain Entity (Pure Dart, Constitution Principle II)

import 'block_period.dart';
import 'deep_work_session.dart';

/// A dedicated deep-work block for a specific date and period.
/// One block exists per date + period combination.
class DeepWorkBlockEntity {
  const DeepWorkBlockEntity({
    required this.id,
    required this.date,
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.sessions,
  });

  /// Unique identifier (UUID)
  final String id;

  /// Date in YYYY-MM-DD format (daily-isolation key)
  final String date;

  /// Period: morning or evening
  final BlockPeriod period;

  /// Block start time in HH:mm format
  final String startTime;

  /// Block end time in HH:mm format
  final String endTime;

  /// Ordered list of deep-work sessions within this block
  final List<DeepWorkSession> sessions;

  /// Creates a copy with updated fields
  DeepWorkBlockEntity copyWith({
    String? id,
    String? date,
    BlockPeriod? period,
    String? startTime,
    String? endTime,
    List<DeepWorkSession>? sessions,
  }) {
    return DeepWorkBlockEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      period: period ?? this.period,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      sessions: sessions ?? this.sessions,
    );
  }

  /// Creates a new block with a session added
  DeepWorkBlockEntity addSession(DeepWorkSession session) {
    return copyWith(sessions: [...sessions, session]);
  }

  /// Creates a new block with a session updated
  DeepWorkBlockEntity updateSession(DeepWorkSession updatedSession) {
    return copyWith(
      sessions: sessions.map((s) => s.id == updatedSession.id ? updatedSession : s).toList(),
    );
  }

  /// Creates a new block with a session removed
  DeepWorkBlockEntity removeSession(String sessionId) {
    return copyWith(
      sessions: sessions.where((s) => s.id != sessionId).toList(),
    );
  }

  /// Gets a session by ID
  DeepWorkSession? getSession(String sessionId) {
    try {
      return sessions.firstWhere((s) => s.id == sessionId);
    } catch (_) {
      return null;
    }
  }

  /// Validates the entity fields
  bool get isValid {
    return _isValidId(id) &&
        _isValidDate(date) &&
        _isValidTime(startTime) &&
        _isValidTime(endTime) &&
        _isValidTimeRange(startTime, endTime) &&
        sessions.every((s) => s.isValid);
  }

  /// Returns validation errors if any
  List<String> get validationErrors {
    final errors = <String>[];
    if (!_isValidId(id)) errors.add('Invalid ID');
    if (!_isValidDate(date)) errors.add('Date must be in YYYY-MM-DD format');
    if (!_isValidTime(startTime)) errors.add('Start time must be in HH:mm format');
    if (!_isValidTime(endTime)) errors.add('End time must be in HH:mm format');
    if (!_isValidTimeRange(startTime, endTime)) errors.add('Start time must be before end time');
    for (final session in sessions) {
      if (!session.isValid) {
        errors.addAll(session.validationErrors.map((e) => 'Session ${session.id}: $e'));
      }
    }
    return errors;
  }

  static bool _isValidId(String id) => id.isNotEmpty;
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

  static bool _isValidTimeRange(String start, String end) {
    final startParts = start.split(':');
    final endParts = end.split(':');
    final startMinutes = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
    return startMinutes < endMinutes;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeepWorkBlockEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          date == other.date &&
          period == other.period &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          _listEquals(sessions, other.sessions);

  bool _listEquals(List<DeepWorkSession> a, List<DeepWorkSession> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      date.hashCode ^
      period.hashCode ^
      startTime.hashCode ^
      endTime.hashCode ^
      sessions.hashCode;

  @override
  String toString() {
    return 'DeepWorkBlockEntity(id: $id, date: $date, period: $period, sessions: ${sessions.length})';
  }
}