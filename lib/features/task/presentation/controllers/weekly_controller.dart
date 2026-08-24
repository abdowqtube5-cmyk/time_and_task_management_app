import 'package:get/get.dart';

import '../../domain/repositories/weekly_draft_repository.dart';
import '../../domain/usecases/delete_draft.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_weekly_items.dart';
import '../../domain/usecases/reschedule_task.dart';
import '../../domain/usecases/retime_task.dart';

/// Controller for the Weekly board (US3). Loads drafts + future tasks and
/// applies reschedule / delete mutations. Re-times on today-drop categorization
/// (FR-010).
class WeeklyController extends GetxController {
  final GetWeeklyItemsUseCase _getWeeklyItems;
  final RescheduleTaskUseCase _rescheduleTask;
  final RetimeTaskUseCase _retimeTask;
  final DeleteTaskUseCase _deleteTask;
  final DeleteDraftUseCase _deleteDraft;

  WeeklyController({
    required GetWeeklyItemsUseCase getWeeklyItems,
    required RescheduleTaskUseCase rescheduleTask,
    required RetimeTaskUseCase retimeTask,
    required DeleteTaskUseCase deleteTask,
    required DeleteDraftUseCase deleteDraft,
  })  : _getWeeklyItems = getWeeklyItems,
        _rescheduleTask = rescheduleTask,
        _retimeTask = retimeTask,
        _deleteTask = deleteTask,
        _deleteDraft = deleteDraft;

  List<WeeklyItem> items = <WeeklyItem>[];
  bool loading = true;
  String? error;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onReady() => super.onReady();

  @override
  void onClose() => super.onClose();

  Future<void> load() async {
    loading = true;
    error = null;
    update();
    try {
      items = await _getWeeklyItems();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    update();
  }

  /// Reschedule a concrete task to [newDate] (date only, FR-008/09). Past-day and
  /// same-day rules are enforced by the repository / UI before calling.
  Future<void> reschedule(String taskId, String newDate) async {
    await _rescheduleTask(taskId, newDate);
    await load();
  }

  /// Today-drop categorization (FR-010): move to today and set the time for the
  /// chosen category.
  Future<void> categorizeToday(String taskId, String time) async {
    final today = _todayKey();
    await _rescheduleTask(taskId, today);
    await _retimeTask(taskId, time);
    await load();
  }

  Future<void> deleteTask(String id) async {
    await _deleteTask(id);
    await load();
  }

  Future<void> deleteDraft(String id) async {
    await _deleteDraft(id);
    await load();
  }

  String _todayKey() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
