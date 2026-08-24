import '../../domain/entities/task_entity.dart';

/// Visual category used by the Today timeline (FR-014).
///
/// The constitution fixes the [TaskEntity] schema to 6 fields with no explicit
/// `type`, so the deep-work vs specific-time distinction is derived from the
/// scheduled hour: morning deep-work (06–11), evening deep-work (17–20), and
/// specific-time otherwise. This keeps storage schema-compliant while still
/// letting the UI render morning/evening focus blocks vs timed cards.
enum TaskCategory { morningDeepWork, eveningDeepWork, specificTime }

TaskCategory classifyTask(TaskEntity task) {
  final hour = int.tryParse(task.time.split(':').first) ?? 12;
  if (hour >= 6 && hour <= 11) return TaskCategory.morningDeepWork;
  if (hour >= 17 && hour <= 20) return TaskCategory.eveningDeepWork;
  return TaskCategory.specificTime;
}

/// Default time placed when a user categorizes a dropped task (FR-010).
String defaultTimeFor(TaskCategory category) {
  switch (category) {
    case TaskCategory.morningDeepWork:
      return '09:00';
    case TaskCategory.eveningDeepWork:
      return '19:00';
    case TaskCategory.specificTime:
      return '14:00';
  }
}
