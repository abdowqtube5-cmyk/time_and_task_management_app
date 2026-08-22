// DeepWorkBlock - Widget for displaying a deep work block with sessions

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/deep_work_session.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/block_period.dart';
import '../controllers/deep_work_schedule_controller.dart';

/// A widget displaying a deep work block (morning/evening) with its sessions
class DeepWorkBlock extends StatelessWidget {
  const DeepWorkBlock({
    super.key,
    required this.block,
  });

  final DeepWorkBlockEntity block;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DeepWorkScheduleController>();
    final periodColor = Color(block.period.colorValue);

    return GlassContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      color: periodColor.withValues(alpha: 0.15),
      borderColor: periodColor.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Block header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: periodColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  block.period == BlockPeriod.morning
                      ? Icons.wb_sunny_outlined
                      : Icons.nights_stay_outlined,
                  color: periodColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      block.period.displayName,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: periodColor,
                      ),
                    ),
                    Text(
                      '${block.startTime} - ${block.endTime}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: periodColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${block.sessions.length} مهام',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: periodColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Sessions list
          if (block.sessions.isEmpty)
            _buildEmptyState(periodColor)
          else
            ...block.sessions.map((session) => _buildSessionCard(session, periodColor, controller)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Color periodColor) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 12,
      blur: 10,
      color: GlassColors.surface,
      borderColor: periodColor.withValues(alpha: 0.3),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 48,
              color: periodColor.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'لا توجد جلسات تركيز',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'اضغط + لإضافة جلسة جديدة',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(DeepWorkSession session, Color periodColor, DeepWorkScheduleController controller) {
    final isCompleted = session.status == TaskStatus.completed;
    final isFailed = session.status == TaskStatus.failed;
    final statusColor = Color(session.status.colorValue);

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      borderRadius: 10,
      blur: 10,
      color: statusColor.withValues(alpha: 0.15),
      borderColor: statusColor.withValues(alpha: 0.4),
      child: Row(
        children: [
          // Status indicator
          GestureDetector(
            onTap: isCompleted || isFailed ? null : () => _showSessionOptions(session, controller),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isCompleted || isFailed
                    ? statusColor
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: statusColor,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : isFailed
                      ? const Icon(Icons.close, color: Colors.white, size: 20)
                      : const Icon(Icons.play_arrow, color: Colors.transparent, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          // Session content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isCompleted || isFailed
                        ? AppColors.onSurfaceVariant
                        : AppColors.onSurface,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (session.description != null &&
                    session.description!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    session.description!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          // Start focus session button
          if (!isCompleted && !isFailed)
            IconButton(
              icon: Icon(
                Icons.timer,
                color: periodColor,
              ),
              onPressed: () => _startFocusSession(session),
            ),
        ],
      ),
    );
  }

  void _showSessionOptions(DeepWorkSession session, DeepWorkScheduleController controller) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              session.title,
              style: AppTextStyles.titleLarge,
            ),
            if (session.description != null && session.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                session.description!,
                style: AppTextStyles.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Get.back();
                controller.completeSession(session.id, TaskStatus.completed);
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('مكتمل'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.completed,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Get.back();
                controller.completeSession(session.id, TaskStatus.failed);
              },
              icon: const Icon(Icons.cancel),
              label: const Text('فاشل'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.failed,
                side: const BorderSide(color: AppColors.failed),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Get.back();
                _startFocusSession(session);
              },
              icon: const Icon(Icons.timer),
              label: const Text('بدء جلسة تركيز (25/5)'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startFocusSession(DeepWorkSession session) {
    Get.toNamed('/focus-session', arguments: session);
  }
}