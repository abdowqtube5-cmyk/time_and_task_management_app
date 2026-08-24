import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../../domain/usecases/add_task.dart';
import '../../domain/usecases/get_draft.dart';
import '../../domain/usecases/get_drafts_for_date.dart';
import '../../domain/usecases/save_draft.dart';

/// Scope choice: create a task for today, or schedule a draft for another day.
enum AddScope { today, otherDay }

/// Task time nature (FR-005): morning deep-work, evening deep-work, or a specific time.
enum TaskType { morning, evening, specific }

/// Controller for the task-add screen (US1). Uses [GetBuilder] + manual
/// [update()] (no reactive state, Principle III). Owns [TextEditingController]s
/// and disposes them in [onClose] (Principle VI).
class TaskAddController extends GetxController {
  final AddTaskUseCase _addTask;
  final SaveDraftUseCase _saveDraft;
  final GetDraftUseCase _getDraft;
  final GetDraftsForDateUseCase _getDraftsForDate;

  TaskAddController({
    required AddTaskUseCase addTask,
    required SaveDraftUseCase saveDraft,
    required GetDraftUseCase getDraft,
    required GetDraftsForDateUseCase getDraftsForDate,
  })  : _addTask = addTask,
        _saveDraft = saveDraft,
        _getDraft = getDraft,
        _getDraftsForDate = getDraftsForDate;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  AddScope scope = AddScope.today;
  TaskType type = TaskType.morning;
  String time = '09:00';
  String targetDate = '';

  bool isPromotion = false;
  bool loading = false;
  bool saved = false;
  String? error;

  @override
  void onInit() {
    super.onInit();
    final draftId = Get.parameters[AppRoutes.paramDraftId];
    if (draftId != null && draftId.isNotEmpty) {
      _beginPromotion(draftId);
      return;
    }
    final date = Get.parameters[AppRoutes.paramDate];
    if (date != null && date.isNotEmpty) {
      // Notification/route pre-seeded an "other day" creation (FR-006).
      scope = AddScope.otherDay;
      targetDate = date;
    }
  }

  @override
  void onReady() => super.onReady();

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  bool get isToday => scope == AddScope.today;

  void setScope(AddScope s) {
    scope = s;
    error = null;
    update();
  }

  void setType(TaskType t) {
    type = t;
    // Snap to a sensible default hour inside the chosen window so the time
    // picker always has a valid, highlighted option.
    time = _defaultTimeFor(t);
    error = null;
    update();
  }

  String _defaultTimeFor(TaskType t) {
    switch (t) {
      case TaskType.morning:
        return '09:00';
      case TaskType.evening:
        return '18:00';
      case TaskType.specific:
        return '12:00';
    }
  }

  void setTime(String t) {
    time = t;
    update();
  }

  void setTargetDate(String d) {
    targetDate = d;
    update();
  }

  Future<void> _beginPromotion(String draftId) async {
    isPromotion = true;
    loading = true;
    update();
    final draft = await _getDraft(draftId);
    loading = false;
    if (draft == null) {
      error = 'تعذر العثور على المسودة';
      update();
      return;
    }
    // Pre-seed the form; the user fills time + type (FR-017).
    titleController.text = draft.title;
    targetDate = draft.targetDate;
    update();
  }

  Future<void> submit() async {
    error = null;
    final title = titleController.text.trim();
    if (title.isEmpty) {
      error = 'العنوان مطلوب';
      update();
      return;
    }
    loading = true;
    update();
    try {
      if (isPromotion) {
        await _addTask(_task(targetDate, title));
        await _chainNextDraft(); // FR-018 sequential chaining
      } else if (scope == AddScope.today) {
        await _addTask(_task(_todayKey(), title));
        _finish();
      } else {
        await _saveDraft(_draft(targetDate, title));
        _finish();
      }
    } catch (e) {
      error = e.toString();
      loading = false;
      update();
    }
  }

  TaskEntity _task(String date, String title) => TaskEntity(
        id: '',
        title: title,
        description: _desc(),
        date: date,
        time: time,
        status: TaskStatus.pending,
      );

  WeeklyDraftEntity _draft(String date, String title) => WeeklyDraftEntity(
        id: '',
        title: title,
        targetDate: date,
        createdAt: DateTime.now().toIso8601String(),
      );

  Future<void> _chainNextDraft() async {
    final remaining = await _getDraftsForDate(targetDate);
    if (remaining.isNotEmpty) {
      // Auto-load the next draft for the same day so the user fills it in turn.
      final next = remaining.first;
      titleController.text = next.title;
      targetDate = next.targetDate;
      time = '09:00';
      type = TaskType.morning;
      descriptionController.clear();
      loading = false;
      update();
    } else {
      _finish();
    }
  }

  void _finish() {
    saved = true;
    loading = false;
    update();
    Future.delayed(const Duration(milliseconds: 600), () => Get.back());
  }

  String _todayKey() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  String? _desc() {
    final v = descriptionController.text.trim();
    return v.isEmpty ? null : v;
  }
}
