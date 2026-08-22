// WeeklyController - Presentation Controller (Constitution Principle III, VI)

import 'package:get/get.dart';
import '../../domain/usecases/get_weekly_items_usecase.dart';
import '../../domain/usecases/reschedule_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/delete_draft_usecase.dart';
import '../../domain/usecases/delete_deep_work_session_usecase.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../../domain/entities/deep_work_block_entity.dart';

/// Controller for Weekly view
class WeeklyController extends GetxController {
  final GetWeeklyItemsUseCase getWeeklyItemsUseCase;
  final RescheduleTaskUseCase rescheduleTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final DeleteDraftUseCase deleteDraftUseCase;
  final DeleteDeepWorkSessionUseCase deleteDeepWorkSessionUseCase;

  WeeklyController({
    required this.getWeeklyItemsUseCase,
    required this.rescheduleTaskUseCase,
    required this.deleteTaskUseCase,
    required this.deleteDraftUseCase,
    required this.deleteDeepWorkSessionUseCase,
  });

  List<dynamic> weeklyItems = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    loadWeeklyItems();
  }

  Future<void> loadWeeklyItems() async {
    isLoading = true;
    update();
    try {
      final result = await getWeeklyItemsUseCase();
      weeklyItems = result;
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> rescheduleTask(String id, String newDate) async {
    await rescheduleTaskUseCase(id, newDate);
    await loadWeeklyItems();
  }

  Future<void> deleteTask(String id) async {
    await deleteTaskUseCase(id);
    await loadWeeklyItems();
  }

  Future<void> deleteDraft(String id) async {
    await deleteDraftUseCase(id);
    await loadWeeklyItems();
  }

  Future<void> deleteDeepWorkSession(String sessionId) async {
    await deleteDeepWorkSessionUseCase(sessionId);
    await loadWeeklyItems();
  }

  /// Handles drag-and-drop to a new day
  Future<void> onDayDrop(String itemId, String newDate, dynamic item) async {
    final today = _today();
    
    // FR-011: Reject past day drops
    if (newDate.compareTo(today) < 0) {
      return; // Rejected
    }
    
    // FR-012: Same day is no-op
    if (item is TaskEntity && item.date == newDate) {
      return; // No-op
    }
    if (item is WeeklyDraftEntity && item.targetDate == newDate) {
      return; // No-op
    }
    if (item is DeepWorkBlockEntity && item.date == newDate) {
      return; // No-op
    }
    
    // FR-010: Drop on today requires categorization
    if (newDate == today) {
      // Navigate to task-add with the item's data
      // This would show a bottom sheet for categorization
      Get.toNamed('/task/add', arguments: {
        'date': today,
        'fromWeekly': true,
        'item': item,
      });
      return;
    }
    
    // Normal reschedule
    if (item is TaskEntity) {
      await rescheduleTask(item.id, newDate);
    } else if (item is WeeklyDraftEntity) {
      // Drafts can be rescheduled by updating targetDate
      // This would need a new use case
    } else if (item is DeepWorkBlockEntity) {
      // Deep work blocks rescheduling would need a new use case
    }
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}