import 'dart:async';

import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/usecases/complete_task.dart';

/// Controller for a deep-work focus session (US2). Runs a 25/5 Timer (research
/// Decision 7). Completion is confirmed EXPLICITLY by the user — no auto-complete
/// (FR-007). The [Timer] is disposed in [onClose] (Principle VI).
class FocusSessionController extends GetxController {
  final CompleteTaskUseCase _completeTask;
  String taskId = '';

  FocusSessionController(this._completeTask);

  Timer? _timer;
  // Guards against a tick firing after the controller is disposed (which would
  // call update() on a torn-down listener list and throw
  // 'Null check operator used on a null value').
  bool _disposed = false;
  int remaining = 25 * 60; // focus seconds
  bool isBreak = false;
  bool finished = false;

  @override
  void onInit() {
    super.onInit();
    taskId = Get.parameters[AppRoutes.paramTaskId] ?? '';
    _start();
  }

  @override
  void onReady() => super.onReady();

  @override
  void onClose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.onClose();
  }

  void _start() {
    _disposed = false;
    finished = false;
    isBreak = false;
    remaining = 25 * 60;
    _tick();
    update();
  }

  void _tick() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      remaining--;
      if (remaining <= 0) {
        if (!isBreak) {
          isBreak = true;
          remaining = 5 * 60; // break
        } else {
          _timer?.cancel();
          finished = true;
          if (!_disposed) update();
          return;
        }
      }
      if (!_disposed) update();
    });
  }

  String get clock {
    final m = (remaining ~/ 60).toString().padLeft(2, '0');
    final s = (remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> confirmComplete() async {
    if (taskId.isNotEmpty) await _completeTask(taskId, TaskStatus.completed);
    Get.back();
  }

  Future<void> confirmFail() async {
    if (taskId.isNotEmpty) await _completeTask(taskId, TaskStatus.failed);
    Get.back();
  }
}
