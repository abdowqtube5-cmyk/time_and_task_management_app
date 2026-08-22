// FocusSessionController - Presentation Controller (Constitution Principle III, VI)

import 'dart:async';
import 'package:get/get.dart';
import '../../domain/entities/deep_work_session.dart';
import '../../domain/entities/task_status.dart';

/// Controller for Focus Session (25/5 timer)
class FocusSessionController extends GetxController {
  DeepWorkSession? session;
  int remainingSeconds = 0;
  bool isRunning = false;
  bool isBreak = false;
  Timer? _timer;

  static const int focusDuration = 25 * 60; // 25 minutes
  static const int breakDuration = 5 * 60; // 5 minutes

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void startSession(DeepWorkSession newSession) {
    session = newSession;
    remainingSeconds = focusDuration;
    isBreak = false;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    isRunning = true;
    update();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        update();
      } else {
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    isRunning = false;
    
    if (!isBreak) {
      // Focus session completed, start break
      isBreak = true;
      remainingSeconds = breakDuration;
      _startTimer();
    } else {
      // Break completed, session fully done
      // User must explicitly confirm completion
      update();
    }
  }

  void pauseResume() {
    if (isRunning) {
      _timer?.cancel();
      isRunning = false;
    } else {
      _startTimer();
    }
    update();
  }

  void confirmComplete() {
    _timer?.cancel();
    isRunning = false;
    // The actual completion is handled by the parent controller
    Get.back(result: TaskStatus.completed);
  }

  void confirmFail() {
    _timer?.cancel();
    isRunning = false;
    Get.back(result: TaskStatus.failed);
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get phaseLabel => isBreak ? 'استراحة' : 'تركيز';
}