/// A lightweight scheduled draft for a future day, not yet promoted to a Task.
///
/// Per data-model.md + FR-006 a draft needs only a [title] and a [targetDate];
/// it has no [time] or [status] until the user accepts the promotion prompt
/// (FR-017) and fills those in via the task-add screen. On promotion the draft
/// is consumed and a full [TaskEntity] is created for [targetDate].
class WeeklyDraftEntity {
  final String id;
  final String title;
  final String targetDate; // YYYY-MM-DD — the future day it is scheduled for
  final String createdAt; // ISO-8601 audit timestamp

  const WeeklyDraftEntity({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.createdAt,
  });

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyDraftEntity &&
          other.id == id &&
          other.title == title &&
          other.targetDate == targetDate &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, title, targetDate, createdAt);
}
