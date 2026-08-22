// TaskAddBinding - Dependency Injection Binding (Constitution Principle V)

import 'package:get/get.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/save_draft_usecase.dart';
import '../../domain/usecases/promote_draft_usecase.dart';
import '../controllers/task_add_controller.dart';

/// Binding for TaskAdd feature
class TaskAddBinding extends Bindings {
  @override
  void dependencies() {
    // Use cases
    Get.lazyPut<AddTaskUseCase>(
      () => AddTaskUseCase(Get.find<TaskRepository>()),
      fenix: true,
    );
    Get.lazyPut<SaveDraftUseCase>(
      () => SaveDraftUseCase(Get.find<WeeklyDraftRepository>()),
      fenix: true,
    );
    Get.lazyPut<PromoteDraftUseCase>(
      () => PromoteDraftUseCase(),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<TaskAddController>(
      () => TaskAddController(
        addTaskUseCase: Get.find<AddTaskUseCase>(),
        saveDraftUseCase: Get.find<SaveDraftUseCase>(),
        promoteDraftUseCase: Get.find<PromoteDraftUseCase>(),
      ),
      fenix: true,
    );
  }
}