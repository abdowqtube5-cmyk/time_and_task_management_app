import 'package:get/get.dart';

import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../../domain/usecases/add_task.dart';
import '../../domain/usecases/complete_task.dart';
import '../../domain/usecases/delete_draft.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_draft.dart';
import '../../domain/usecases/get_drafts_for_date.dart';
import '../../domain/usecases/get_today_tasks.dart';
import '../../domain/usecases/get_weekly_items.dart';
import '../../domain/usecases/promote_draft.dart';
import '../../domain/usecases/reschedule_task.dart';
import '../../domain/usecases/retime_task.dart';
import '../../domain/usecases/save_draft.dart';
import '../controllers/task_add_controller.dart';
import '../controllers/today_controller.dart';
import '../controllers/weekly_controller.dart';

/// Presentation-layer binding (constitution Principle V): registers every
/// use-case and controller lazily. Composed by [AppBinding] so the whole graph
/// is wired once at startup. No empty placeholders — every dependency is
/// provided explicitly.
class TaskBinding extends Bindings {
  @override
  void dependencies() {
    // --- Use-cases (pure Dart, depend only on repository interfaces) ---
    Get.lazyPut<AddTaskUseCase>(
      () => AddTaskUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<SaveDraftUseCase>(
      () => SaveDraftUseCase(Get.find<WeeklyDraftRepository>()),
    );
    Get.lazyPut<PromoteDraftUseCase>(() => const PromoteDraftUseCase());
    Get.lazyPut<GetTodayTasksUseCase>(
      () => GetTodayTasksUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<CompleteTaskUseCase>(
      () => CompleteTaskUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<RetimeTaskUseCase>(
      () => RetimeTaskUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<RescheduleTaskUseCase>(
      () => RescheduleTaskUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<DeleteTaskUseCase>(
      () => DeleteTaskUseCase(Get.find<TaskRepository>()),
    );
    Get.lazyPut<DeleteDraftUseCase>(
      () => DeleteDraftUseCase(Get.find<WeeklyDraftRepository>()),
    );
    Get.lazyPut<GetWeeklyItemsUseCase>(
      () => GetWeeklyItemsUseCase(Get.find<WeeklyDraftRepository>()),
    );
    Get.lazyPut<GetDraftUseCase>(
      () => GetDraftUseCase(Get.find<WeeklyDraftRepository>()),
    );
    Get.lazyPut<GetDraftsForDateUseCase>(
      () => GetDraftsForDateUseCase(Get.find<WeeklyDraftRepository>()),
    );

    // --- Controllers (depend on use-cases) ---
    Get.lazyPut<TaskAddController>(() => TaskAddController(
          addTask: Get.find<AddTaskUseCase>(),
          saveDraft: Get.find<SaveDraftUseCase>(),
          getDraft: Get.find<GetDraftUseCase>(),
          getDraftsForDate: Get.find<GetDraftsForDateUseCase>(),
        ));
    Get.lazyPut<TodayController>(() => TodayController(
          getTodayTasks: Get.find<GetTodayTasksUseCase>(),
          completeTask: Get.find<CompleteTaskUseCase>(),
          retimeTask: Get.find<RetimeTaskUseCase>(),
        ));
    // NOTE: FocusSessionController is intentionally NOT registered here. It is
    // route-scoped (see AppRoutes.focusSession binding) so it is created fresh
    // and disposed on every entry/exit — guaranteeing the 25/5 Timer restarts
    // and is cancelled cleanly (Principle VI).
    Get.lazyPut<WeeklyController>(() => WeeklyController(
          getWeeklyItems: Get.find<GetWeeklyItemsUseCase>(),
          rescheduleTask: Get.find<RescheduleTaskUseCase>(),
          retimeTask: Get.find<RetimeTaskUseCase>(),
          deleteTask: Get.find<DeleteTaskUseCase>(),
          deleteDraft: Get.find<DeleteDraftUseCase>(),
        ));
  }
}
