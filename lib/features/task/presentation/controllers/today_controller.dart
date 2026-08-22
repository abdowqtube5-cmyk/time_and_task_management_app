// TodayController - Presentation Controller (Constitution Principle III, VI)

import 'package:get/get.dart';
import '../../domain/usecases/get_today_tasks_usecase.dart';
import '../../domain/usecases/complete_task_usecase.dart';
import '../../domain/usecases/retime_task_usecase.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

/// Controller for Today view
class TodayController extends GetxController {
  final GetTodayTasksUseCase getTodayTasksUseCase;
  final CompleteTaskUseCase completeTaskUseCase;
  final RetimeTaskUseCase retimeTaskUseCase;

  TodayController({
    required this.getTodayTasksUseCase,
    required this.completeTaskUseCase,
    required this.retimeTaskUseCase,
  });

  List<TaskEntity> tasks = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks() async {
    isLoading = true;
    update();
    try {
      final result = await getTodayTasksUseCase();
      tasks = result;
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> completeTask(String id, bool isCompleted) async {
    final status = isCompleted ? TaskStatus.completed : TaskStatus.failed;
    await completeTaskUseCase(id, status);
    await loadTasks();
  }

  Future<void> retimeTask(String id, String newTime) async {
    await retimeTaskUseCase(id, newTime);
    await loadTasks();
  }
}