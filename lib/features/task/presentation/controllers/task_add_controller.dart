// TaskAddController - Presentation Controller (Constitution Principle III, VI)

import 'package:get/get.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/save_draft_usecase.dart';
import '../../domain/usecases/promote_draft_usecase.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/block_period.dart';

/// Controller for Task Add flow
class TaskAddController extends GetxController {
  final AddTaskUseCase addTaskUseCase;
  final SaveDraftUseCase saveDraftUseCase;
  final PromoteDraftUseCase promoteDraftUseCase;

  TaskAddController({
    required this.addTaskUseCase,
    required this.saveDraftUseCase,
    required this.promoteDraftUseCase,
  });

  String title = '';
  String description = '';
  String selectedDate = '';
  String selectedTime = '';
  BlockPeriod? selectedPeriod;
  bool isSpecificTime = true;
  bool isToday = true;
  bool isLoading = false;
  String draftId = '';

  @override
  void onInit() {
    super.onInit();
    _initializeFromArgs();
  }

  void _initializeFromArgs() {
    final args = Get.arguments;
    if (args != null && args is Map) {
      if (args['draftId'] != null) {
        draftId = args['draftId'] as String;
        // Load draft and pre-fill
        _loadDraft(args['draftId'] as String);
      }
      if (args['date'] != null) {
        selectedDate = args['date'] as String;
        isToday = selectedDate == _today();
      }
    }
    
    if (selectedDate.isEmpty) {
      selectedDate = _today();
    }
    if (selectedTime.isEmpty) {
      selectedTime = '09:00';
    }
  }

  Future<void> _loadDraft(String id) async {
    // Draft loading would be implemented here
    // For now, just mark as not today
    isToday = false;
    update();
  }

  Future<void> saveTask() async {
    if (title.trim().isEmpty) return;
    if (isToday && isSpecificTime && selectedTime.isEmpty) return;
    if (isToday && !isSpecificTime && selectedPeriod == null) return;

    isLoading = true;
    update();
    try {
      if (isToday) {
        if (isSpecificTime) {
          await addTaskUseCase(
            title: title,
            description: description.isEmpty ? null : description,
            date: selectedDate,
            time: selectedTime,
            status: TaskStatus.pending,
          );
        } else {
          // Deep work session - handled differently
          await addTaskUseCase(
            title: title,
            description: description.isEmpty ? null : description,
            date: selectedDate,
            time: selectedPeriod!.defaultStartTime,
            status: TaskStatus.pending,
          );
        }
      } else {
        await saveDraftUseCase(
          title: title,
          targetDate: selectedDate,
        );
      }
      Get.back();
    } finally {
      isLoading = false;
      update();
    }
  }

  void toggleToday() {
    isToday = !isToday;
    if (isToday) {
      selectedDate = _today();
    }
    update();
  }

  void toggleType() {
    isSpecificTime = !isSpecificTime;
    update();
  }

  void setPeriod(BlockPeriod period) {
    selectedPeriod = period;
    update();
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}