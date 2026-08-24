import 'package:get/get.dart';

import '../../features/task/domain/usecases/add_task.dart';
import '../../features/task/domain/usecases/complete_task.dart';
import '../../features/task/domain/usecases/get_draft.dart';
import '../../features/task/domain/usecases/get_drafts_for_date.dart';
import '../../features/task/domain/usecases/save_draft.dart';
import '../../features/task/presentation/controllers/focus_session_controller.dart';
import '../../features/task/presentation/controllers/task_add_controller.dart';
import '../../features/task/presentation/pages/focus_session_page.dart';
import '../../features/task/presentation/pages/task_add_page.dart';
import '../../features/task/presentation/pages/today_page.dart';
import '../../features/task/presentation/pages/weekly_page.dart';

/// GetX named routes (constitution Principle IV + contracts/navigation.md).
class AppRoutes {
  static const String today = '/today';
  static const String weekly = '/weekly';
  static const String taskAdd = '/task/add';
  static const String focusSession = '/focus-session';

  /// Query-param keys.
  static const String paramDate = 'date';
  static const String paramDraftId = 'draftId';
  static const String paramTaskId = 'taskId';

  // Most use-cases and controllers are registered once by the app's initial
  // binding (AppBinding -> TaskBinding). The focus-session controller is the
  // exception: it is route-scoped below so it is recreated and disposed on
  // every entry/exit, restarting its 25/5 Timer cleanly (Principle VI).
  static final List<GetPage> pages = <GetPage>[
    GetPage(name: today, page: () => const TodayPage()),
    GetPage(name: weekly, page: () => const WeeklyPage()),
    // The add screen is a transient, controller-owning route. Register the
    // controller route-scoped (like focusSession) so it is created fresh on
    // every entry and disposed on exit: this resets the form and disposes the
    // TextEditingControllers. Critically, it also prevents the global
    // lazyPut from being deleted by SmartManagement on route pop — which left
    // the second open to crash with 'Null check operator used on a null value'.
    GetPage(
      name: taskAdd,
      page: () => const TaskAddPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TaskAddController>(
          () => TaskAddController(
            addTask: Get.find<AddTaskUseCase>(),
            saveDraft: Get.find<SaveDraftUseCase>(),
            getDraft: Get.find<GetDraftUseCase>(),
            getDraftsForDate: Get.find<GetDraftsForDateUseCase>(),
          ),
        );
      }),
    ),
    GetPage(
      name: focusSession,
      page: () => const FocusSessionPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<FocusSessionController>(
          () => FocusSessionController(Get.find<CompleteTaskUseCase>()),
        );
      }),
    ),
  ];
}
