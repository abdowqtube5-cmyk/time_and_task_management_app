// TodayBinding - Dependency Injection Binding (Constitution Principle V)

import 'package:get/get.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/deep_work_schedule_repository.dart';
import '../../domain/usecases/get_today_tasks_usecase.dart';
import '../../domain/usecases/complete_task_usecase.dart';
import '../../domain/usecases/retime_task_usecase.dart';
import '../../domain/usecases/get_deep_work_blocks_usecase.dart';
import '../../domain/usecases/complete_deep_work_session_usecase.dart';
import '../controllers/today_controller.dart';
import '../controllers/deep_work_schedule_controller.dart';
import '../controllers/focus_session_controller.dart';

/// Binding for Today feature
class TodayBinding extends Bindings {
  @override
  void dependencies() {
    // Use cases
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
    Get.lazyPut<GetDeepWorkBlocksUseCase>(
      () => GetDeepWorkBlocksUseCase(Get.find<DeepWorkScheduleRepository>()),
      fenix: true,
    );
    Get.lazyPut<CompleteDeepWorkSessionUseCase>(
      () => CompleteDeepWorkSessionUseCase(Get.find<DeepWorkScheduleRepository>()),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<TodayController>(
      () => TodayController(
        getTodayTasksUseCase: Get.find<GetTodayTasksUseCase>(),
        completeTaskUseCase: Get.find<CompleteTaskUseCase>(),
        retimeTaskUseCase: Get.find<RetimeTaskUseCase>(),
      ),
      fenix: true,
    );
    Get.lazyPut<DeepWorkScheduleController>(
      () => DeepWorkScheduleController(
        getDeepWorkBlocksUseCase: Get.find<GetDeepWorkBlocksUseCase>(),
        completeDeepWorkSessionUseCase: Get.find<CompleteDeepWorkSessionUseCase>(),
      ),
      fenix: true,
    );
    Get.lazyPut<FocusSessionController>(
      () => FocusSessionController(),
      fenix: true,
    );
  }
}