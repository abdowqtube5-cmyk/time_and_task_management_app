import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/repositories/task_repository.dart';
import 'package:time_and_task_management_app/features/task/domain/repositories/weekly_draft_repository.dart';
import 'package:time_and_task_management_app/features/task/domain/repositories/deep_work_schedule_repository.dart';

/// Mock implementation of TaskRepository for testing
class MockTaskRepository implements TaskRepository {
  final Map<String, TaskEntity> _tasks = {};

  @override
  Future<TaskEntity> addTask(TaskEntity task) async {
    _tasks[task.id] = task;
    return task;
  }

  @override
  Future<List<TaskEntity>> getTodayTasks() async {
    final today = _today();
    return _tasks.values.where((t) => t.date == today).toList();
  }

  @override
  Future<List<TaskEntity>> getTasksByDate(String date) async {
    return _tasks.values.where((t) => t.date == date).toList();
  }

  @override
  Future<TaskEntity> rescheduleTask(String id, String newDate) async {
    final task = _tasks[id];
    if (task == null) throw StateError('Task not found: $id');
    final updated = task.copyWith(date: newDate);
    _tasks[id] = updated;
    return updated;
  }

  @override
  Future<TaskEntity> retimeTask(String id, String newTime) async {
    final task = _tasks[id];
    if (task == null) throw StateError('Task not found: $id');
    final updated = task.copyWith(time: newTime);
    _tasks[id] = updated;
    return updated;
  }

  @override
  Future<TaskEntity> completeTask(String id, TaskStatus status) async {
    final task = _tasks[id];
    if (task == null) throw StateError('Task not found: $id');
    final updated = task.copyWith(status: status);
    _tasks[id] = updated;
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.remove(id);
  }

  @override
  Future<List<TaskEntity>> getFutureTasks() async {
    final today = _today();
    return _tasks.values.where((t) => t.date.compareTo(today) >= 0).toList();
  }

  void clear() => _tasks.clear();
  void addTaskDirect(TaskEntity task) => _tasks[task.id] = task;

  Future<TaskEntity?> getTask(String id) async => _tasks[id];

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

/// Mock implementation of WeeklyDraftRepository for testing
class MockWeeklyDraftRepository implements WeeklyDraftRepository {
  final Map<String, WeeklyDraftEntity> _drafts = {};

  @override
  Future<WeeklyDraftEntity> saveDraft(WeeklyDraftEntity draft) async {
    _drafts[draft.id] = draft;
    return draft;
  }

  @override
  Future<List<dynamic>> getWeeklyItems() async {
    return _drafts.values.toList();
  }

  @override
  Future<List<WeeklyDraftEntity>> getDraftsForDate(String date) async {
    return _drafts.values.where((d) => d.targetDate == date).toList();
  }

  @override
  Future<TaskEntity> promoteDraft(String draftId) async {
    final draft = _drafts[draftId];
    if (draft == null) throw StateError('Draft not found: $draftId');
    _drafts.remove(draftId);
    return TaskEntity(
      id: draft.id,
      title: draft.title,
      description: null,
      date: draft.targetDate,
      time: '00:00',
      status: TaskStatus.pending,
    );
  }

  @override
  Future<void> deleteDraft(String id) async {
    _drafts.remove(id);
  }

  void clear() => _drafts.clear();
  void addDraftDirect(WeeklyDraftEntity draft) => _drafts[draft.id] = draft;
}

/// Mock implementation of DeepWorkScheduleRepository for testing
class MockDeepWorkScheduleRepository implements DeepWorkScheduleRepository {
  final Map<String, DeepWorkBlockEntity> _blocks = {};

  @override
  Future<List<DeepWorkBlockEntity>> getBlocksForDate(String date) async {
    return _blocks.values.where((b) => b.date == date).toList();
  }

  @override
  Future<DeepWorkBlockEntity> addSession(String blockId, DeepWorkSession session) async {
    final block = _blocks[blockId];
    if (block == null) throw StateError('Block not found: $blockId');
    final updated = block.addSession(session);
    _blocks[blockId] = updated;
    return updated;
  }

  @override
  Future<DeepWorkBlockEntity> completeSession(String sessionId, TaskStatus status) async {
    for (final entry in _blocks.entries) {
      final block = entry.value;
      if (block.sessions.any((s) => s.id == sessionId)) {
        final updated = block.updateSession(
          block.sessions.firstWhere((s) => s.id == sessionId).copyWith(status: status),
        );
        _blocks[entry.key] = updated;
        return updated;
      }
    }
    throw StateError('Session not found: $sessionId');
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    for (final entry in _blocks.entries) {
      final block = entry.value;
      if (block.sessions.any((s) => s.id == sessionId)) {
        final updated = block.removeSession(sessionId);
        _blocks[entry.key] = updated;
        return;
      }
    }
    throw StateError('Session not found: $sessionId');
  }

  void clear() => _blocks.clear();
  void addBlockDirect(DeepWorkBlockEntity block) => _blocks[block.id] = block;
}