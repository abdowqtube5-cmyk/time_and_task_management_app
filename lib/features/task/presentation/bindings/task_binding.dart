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
    // Registered `permanent: true`: use-cases are app-lifetime, stateless
    // singletons. Without this, SmartManagement deletes a use-case the first
    // time a ROUTE binding instantiates it (e.g. the task-add / focus-session
    // route bindings call Get.find<AddTaskUseCase>() / Get.find<
    // CompleteTaskUseCase>()), tagging it to that route and deleting it on
    // pop — so the 2nd open crashes with "X not found". `fenix: true` keeps
    // the factory after a route-pop delete, so the next find() recreates the
    // instance instead of throwing. (The repositories are already `permanent`
    // via Get.put in injection.dart.)
    Get.lazyPut<AddTaskUseCase>(
      () => AddTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<SaveDraftUseCase>(
      () => SaveDraftUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );
    Get.lazyPut<PromoteDraftUseCase>(() => const PromoteDraftUseCase(),
        fenix: true);
    Get.lazyPut<GetTodayTasksUseCase>(
      () => GetTodayTasksUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<CompleteTaskUseCase>(
      () => CompleteTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<RetimeTaskUseCase>(
      () => RetimeTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<RescheduleTaskUseCase>(
      () => RescheduleTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteTaskUseCase>(
      () => DeleteTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteDraftUseCase>(
      () => DeleteDraftUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetWeeklyItemsUseCase>(
      () => GetWeeklyItemsUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetDraftUseCase>(
      () => GetDraftUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );
    Get.lazyPut<GetDraftsForDateUseCase>(
      () => GetDraftsForDateUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );

    // --- Controllers (depend on use-cases) ---
    // NOTE: TaskAddController is intentionally NOT registered here. It is
    // route-scoped on AppRoutes.taskAdd (see app_routes.dart) so it is created
    // fresh and disposed on every entry/exit, and to avoid SmartManagement
    // deleting a transient route's controller from this global container.
    // FocusSessionController follows the same route-scoped pattern.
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
