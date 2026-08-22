// HourlyTimeline - Widget for displaying specific-time tasks in an hourly timeline

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../controllers/today_controller.dart';
import 'task_card.dart';

/// Hourly timeline showing specific-time tasks for today
class HourlyTimeline extends GetView<TodayController> {
  const HourlyTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TodayController>(
      builder: (c) {
        if (c.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final specificTimeTasks = c.tasks
            .where((t) => t.status == TaskStatus.pending)
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));

        if (specificTimeTasks.isEmpty) {
          return const SizedBox.shrink();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: specificTimeTasks.length,
          itemBuilder: (context, index) {
            final task = specificTimeTasks[index];
            return TaskCard(
              task: task,
              onTap: () => _showTaskOptions(context, task, c),
              onRetime: (newTime) => c.retimeTask(task.id, newTime),
              onComplete: (bool isCompleted) => c.completeTask(task.id, isCompleted),
            );
          },
        );
      },
    );
  }

  void _showTaskOptions(BuildContext context, TaskEntity task, TodayController c) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              task.title,
              style: AppTextStyles.titleLarge,
            ),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.description!,
                style: AppTextStyles.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'الوقت: ${task.time}',
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      _showRetimerPicker(context, task, c);
                    },
                    icon: const Icon(Icons.access_time),
                    label: const Text('إعادة جدولة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      c.completeTask(task.id, true);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('مكتمل'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.completed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      c.completeTask(task.id, false);
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('فاشل'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.failed,
                      side: const BorderSide(color: AppColors.failed),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRetimerPicker(BuildContext context, TaskEntity task, TodayController c) {
    TimeOfDay selectedTime = TimeOfDay(
      hour: int.parse(task.time.split(':')[0]),
      minute: int.parse(task.time.split(':')[1]),
    );

    showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppColors.surface,
              hourMinuteTextColor: AppColors.onSurface,
              dayPeriodTextColor: AppColors.onSurface,
              dialHandColor: AppColors.morningBlock,
              dialBackgroundColor: GlassColors.surface,
            ),
          ),
          child: child!,
        );
      },
    ).then((pickedTime) {
      if (pickedTime != null && pickedTime != selectedTime) {
        final newTime =
            '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
        c.retimeTask(task.id, newTime);
      }
    });
  }
}