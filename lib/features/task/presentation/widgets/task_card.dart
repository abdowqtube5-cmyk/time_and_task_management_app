// TaskCard - Widget for displaying a specific-time task card

import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

/// A draggable task card for specific-time tasks
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onRetime,
    this.onComplete,
  });

  final TaskEntity task;
  final VoidCallback? onTap;
  final Function(String newTime)? onRetime;
  final Function(bool isCompleted)? onComplete;

  @override
  Widget build(BuildContext context) {
    final statusColor = Color(task.status.colorValue);
    final isCompleted = task.status == TaskStatus.completed;
    final isFailed = task.status == TaskStatus.failed;

    return GlassContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      borderRadius: 12,
      blur: 10,
      color: statusColor.withValues(alpha: 0.15),
      borderColor: statusColor.withValues(alpha: 0.5),
      child: Row(
        children: [
          // Time indicator
          Container(
            width: 60,
            alignment: Alignment.centerRight,
            child: Text(
              task.time,
              style: AppTextStyles.timeStyle.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Vertical line with status dot
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
              ),
              if (!isCompleted && !isFailed)
                Expanded(
                  child: Container(
                    width: 2,
                    color: GlassColors.border,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Task content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isCompleted || isFailed
                        ? AppColors.onSurfaceVariant
                        : AppColors.onSurface,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (task.description != null && task.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    task.description!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                // Status badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    task.status.displayName,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: statusColor,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Drag handle
          if (!isCompleted && !isFailed)
            Icon(
              Icons.drag_indicator,
              color: AppColors.onSurfaceVariant,
              size: 24,
            ),
        ],
      ),
    );
  }
}