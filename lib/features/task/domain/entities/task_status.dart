/// Task lifecycle status.
///
/// Per constitution + FR-004 the value is EXACTLY one of three:
/// [pending], [completed], or [failed]. No other status is permitted.
enum TaskStatus {
  pending,
  completed,
  failed;

  /// Parse from a stored string. Throws on any unknown value to keep the
  /// three-value invariant (FR-004) airtight.
  static TaskStatus fromString(String value) => switch (value) {
        'pending' => TaskStatus.pending,
        'completed' => TaskStatus.completed,
        'failed' => TaskStatus.failed,
        _ =>
          throw ArgumentError('Unknown TaskStatus: $value (must be pending|completed|failed)'),
      };

  @override
  String toString() => name;
}
