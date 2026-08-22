// BlockPeriod enum - Domain Entity (Pure Dart, Constitution Principle II)

enum BlockPeriod {
  morning,
  evening;

  /// Creates a BlockPeriod from a string value
  static BlockPeriod fromString(String value) {
    switch (value) {
      case 'morning':
        return BlockPeriod.morning;
      case 'evening':
        return BlockPeriod.evening;
      default:
        throw ArgumentError('Invalid BlockPeriod value: $value');
    }
  }

  /// Returns the string representation for storage
  String get value => name;

  /// Returns the display name for UI (Arabic)
  String get displayName {
    switch (this) {
      case BlockPeriod.morning:
        return 'صباحي';
      case BlockPeriod.evening:
        return 'مسائي';
    }
  }

  /// Default start time for this period
  String get defaultStartTime {
    switch (this) {
      case BlockPeriod.morning:
        return '08:00';
      case BlockPeriod.evening:
        return '20:00';
    }
  }

  /// Default end time for this period
  String get defaultEndTime {
    switch (this) {
      case BlockPeriod.morning:
        return '12:00';
      case BlockPeriod.evening:
        return '23:00';
    }
  }

  /// Color associated with this period (per Constitution color semantics)
  int get colorValue {
    switch (this) {
      case BlockPeriod.morning:
        return 0xFF4CAF50; // Green
      case BlockPeriod.evening:
        return 0xFF9C27B0; // Purple
    }
  }
}