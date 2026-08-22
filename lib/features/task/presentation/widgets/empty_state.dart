// EmptyState - Widget for displaying empty states in Today and Weekly views

import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';

/// Empty state widget with customizable message and action
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassContainer(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        borderRadius: 20,
        blur: 15,
        color: GlassColors.surfaceStrong,
        borderColor: GlassColors.border,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: GlassColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: GlassColors.border, width: 1),
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Specific empty state for Today view
class TodayEmptyState extends StatelessWidget {
  const TodayEmptyState({
    super.key,
    required this.onAddTask,
  });

  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.today_outlined,
      title: 'لا توجد مهام لليوم',
      message: 'ابدأ يومك بإضافة مهمة جديدة\nأو جلسة تركيز صباحية/مسائية',
      actionLabel: 'إضافة مهمة',
      onAction: onAddTask,
    );
  }
}

/// Specific empty state for Weekly view
class WeeklyEmptyState extends StatelessWidget {
  const WeeklyEmptyState({
    super.key,
    required this.onAddTask,
  });

  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.calendar_month_outlined,
      title: 'الأسبوع فارغ',
      message: 'لا توجد مهام مجدولة أو مسودات\nقم بجدولة مهام للأيام القادمة',
      actionLabel: 'جدولة مهمة',
      onAction: onAddTask,
    );
  }
}