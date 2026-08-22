// WeeklyGrid - Widget for displaying the weekly view with drag-and-drop

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/weekly_draft_entity.dart';
import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/block_period.dart';
import '../controllers/weekly_controller.dart';
import 'empty_state.dart';

/// Weekly grid showing days with draggable items
class WeeklyGrid extends GetView<WeeklyController> {
  const WeeklyGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeeklyController>(
      builder: (c) {
        if (c.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.weeklyItems.isEmpty) {
          return WeeklyEmptyState(onAddTask: () => Get.toNamed('/task/add'));
        }

        // Group items by date
        final itemsByDate = <String, List<dynamic>>{};
        for (final item in c.weeklyItems) {
          String date;
          if (item is TaskEntity) {
            date = item.date;
          } else if (item is WeeklyDraftEntity) {
            date = item.targetDate;
          } else if (item is DeepWorkBlockEntity) {
            date = item.date;
          } else {
            continue;
          }
          itemsByDate.putIfAbsent(date, () => []).add(item);
        }

        // Sort dates
        final sortedDates = itemsByDate.keys.toList()..sort();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sortedDates.length,
          itemBuilder: (context, index) {
            final date = sortedDates[index];
            final items = itemsByDate[date]!;
            return _buildDayColumn(context, date, items, c);
          },
        );
      },
    );
  }

  Widget _buildDayColumn(BuildContext context, String date, List<dynamic> items, WeeklyController c) {
    final today = _today();
    final isToday = date == today;
    final isPast = date.compareTo(today) < 0;
    final dayName = _getDayName(date);
    final dayNumber = _getDayNumber(date);

    return DragTarget<Object>(
      builder: (context, candidateData, rejectedData) {
        final isDragOver = candidateData.isNotEmpty;
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          borderRadius: 16,
          blur: isDragOver ? 20 : 10,
          color: isDragOver
              ? AppColors.morningBlock.withValues(alpha: 0.2)
              : isToday
                  ? AppColors.morningBlock.withValues(alpha: 0.1)
                  : GlassColors.surface,
          borderColor: isDragOver
              ? AppColors.morningBlock
              : isToday
                  ? AppColors.morningBlock.withValues(alpha: 0.5)
                  : GlassColors.border,
          borderWidth: isDragOver ? 2 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day header
              Row(
                children: [
                  Container(
                    width: 50,
                    child: Column(
                      children: [
                        Text(
                          dayName,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: isToday ? AppColors.morningBlock : AppColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          dayNumber,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: isToday ? AppColors.morningBlock : AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isToday)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.morningBlock,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'اليوم',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.onSurface,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Items in this day
              if (items.isEmpty)
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: GlassColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: GlassColors.border,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'اسحب المهام إلى هنا',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...items.map((item) => _buildDraggableItem(item, isToday, isPast)).toList(),
            ],
          ),
        );
      },
      onAcceptWithDetails: (details) {
        final item = details.data;
        if (item is TaskEntity) {
          c.onDayDrop(item.id, date, item);
        } else if (item is WeeklyDraftEntity) {
          c.onDayDrop(item.id, date, item);
        } else if (item is DeepWorkBlockEntity) {
          c.onDayDrop(item.id, date, item);
        }
      },
    );
  }

  Widget _buildDraggableItem(dynamic item, bool isToday, bool isPast) {
    if (item is TaskEntity) {
      return Draggable<TaskEntity>(
        data: item,
        feedback: _buildTaskCard(item, isToday, isPast, isDragging: true),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _buildTaskCard(item, isToday, isPast),
        ),
        child: _buildTaskCard(item, isToday, isPast),
      );
    } else if (item is WeeklyDraftEntity) {
      return Draggable<WeeklyDraftEntity>(
        data: item,
        feedback: _buildDraftCard(item, isToday, isPast, isDragging: true),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _buildDraftCard(item, isToday, isPast),
        ),
        child: _buildDraftCard(item, isToday, isPast),
      );
    } else if (item is DeepWorkBlockEntity) {
      return Draggable<DeepWorkBlockEntity>(
        data: item,
        feedback: _buildBlockCard(item, isToday, isPast, isDragging: true),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _buildBlockCard(item, isToday, isPast),
        ),
        child: _buildBlockCard(item, isToday, isPast),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTaskCard(TaskEntity task, bool isToday, bool isPast, {bool isDragging = false}) {
    final statusColor = Color(task.status.colorValue);
    return Material(
      color: Colors.transparent,
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        borderRadius: 10,
        blur: 10,
        color: statusColor.withValues(alpha: 0.15),
        borderColor: statusColor.withValues(alpha: 0.4),
        child: Row(
          children: [
            Container(
              width: 40,
              alignment: Alignment.centerRight,
              child: Text(
                task.time,
                style: AppTextStyles.timeStyle.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: task.status == TaskStatus.completed
                          ? AppColors.onSurfaceVariant
                          : AppColors.onSurface,
                    ),
                  ),
                  Text(
                    'مهمة محددة الوقت',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isToday || isPast)
              Icon(
                Icons.lock,
                color: AppColors.onSurfaceVariant,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraftCard(WeeklyDraftEntity draft, bool isToday, bool isPast, {bool isDragging = false}) {
    return Material(
      color: Colors.transparent,
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        borderRadius: 10,
        blur: 10,
        color: AppColors.specificTimeTask.withValues(alpha: 0.15),
        borderColor: AppColors.specificTimeTask.withValues(alpha: 0.4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.specificTimeTask.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.drafts_outlined,
                color: AppColors.specificTimeTask,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.title,
                    style: AppTextStyles.bodyLarge,
                  ),
                  Text(
                    'مسودة',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.morningBlock.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ترقية',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.morningBlock,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockCard(DeepWorkBlockEntity block, bool isToday, bool isPast, {bool isDragging = false}) {
    final periodColor = Color(block.period.colorValue);
    return Material(
      color: Colors.transparent,
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        borderRadius: 10,
        blur: 10,
        color: periodColor.withValues(alpha: 0.15),
        borderColor: periodColor.withValues(alpha: 0.4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: periodColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                block.period == BlockPeriod.morning
                    ? Icons.wb_sunny_outlined
                    : Icons.nights_stay_outlined,
                color: periodColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${block.period.displayName} (${block.sessions.length} جلسات)',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: periodColor,
                    ),
                  ),
                  Text(
                    'كتلة تركيز',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isToday || isPast)
              Icon(
                Icons.lock,
                color: AppColors.onSurfaceVariant,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _getDayName(String date) {
    final dt = DateTime.parse(date);
    const days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    return days[dt.weekday % 7];
  }

  String _getDayNumber(String date) {
    final dt = DateTime.parse(date);
    return dt.day.toString();
  }
}