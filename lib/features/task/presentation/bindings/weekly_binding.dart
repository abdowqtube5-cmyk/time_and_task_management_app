// WeeklyBinding - Dependency Injection Binding (Constitution Principle V)

import 'package:get/get.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../../domain/repositories/deep_work_schedule_repository.dart';
import '../../domain/usecases/get_weekly_items_usecase.dart';
import '../../domain/usecases/reschedule_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/delete_draft_usecase.dart';
import '../../domain/usecases/delete_deep_work_session_usecase.dart';
import '../controllers/weekly_controller.dart';

/// Binding for Weekly feature
class WeeklyBinding extends Bindings {
  @override
  void dependencies() {
    // Use cases
    Get.lazyPut<GetWeeklyItemsUseCase>(
      () => GetWeeklyItemsUseCase(
        Get.find<TaskRepository>(),
        Get.find<WeeklyDraftRepository>(),
        Get.find<DeepWorkScheduleRepository>(),
      ),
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
    Get.lazyPut<DeleteDeepWorkSessionUseCase>(
      () => DeleteDeepWorkSessionUseCase(Get.find<DeepWorkScheduleRepository>()),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<WeeklyController>(
      () => WeeklyController(
        getWeeklyItemsUseCase: Get.find<GetWeeklyItemsUseCase>(),
        rescheduleTaskUseCase: Get.find<RescheduleTaskUseCase>(),
        deleteTaskUseCase: Get.find<DeleteTaskUseCase>(),
        deleteDraftUseCase: Get.find<DeleteDraftUseCase>(),
        deleteDeepWorkSessionUseCase: Get.find<DeleteDeepWorkSessionUseCase>(),
      ),
      fenix: true,
    );
  }
}