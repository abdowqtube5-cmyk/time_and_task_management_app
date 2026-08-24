import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../controllers/weekly_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_category.dart';
import '../widgets/weekly_grid.dart';

/// Weekly tab (US3): drag-to-reschedule with today/same-day/past-day rules
/// (FR-008/09/10/11/12) and weekly-only delete (FR-15/16).
class WeeklyPage extends StatelessWidget {
  const WeeklyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('الأسبوع')),
      body: GetBuilder<WeeklyController>(
        builder: (c) {
          if (c.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.error != null) return Center(child: Text(c.error!));
          if (c.items.isEmpty) {
            return EmptyState(
              message: 'خطّط أسبوعك — لا شيء مجدول بعد',
            );
          }
          return WeeklyGrid(
            items: c.items,
            onDrop: (item, date) => _handleDrop(c, item, date),
            onDelete: (item) => _handleDelete(c, item),
          );
        },
      ),
    );
  }

  void _handleDrop(WeeklyController c, WeeklyItem item, String targetDate) {
    if (item.isDraft) return; // drafts are not drag-rescheduled
    final id = item.task!.id;
    final today = _todayPlus(0);
    if (targetDate == item.task!.date) return; // same-day no-op (FR-012)
    if (targetDate.compareTo(today) < 0) {
      Get.snackbar('مرفوض', 'لا يمكن نقل مهمة إلى يوم سابق',
          snackPosition: SnackPosition.BOTTOM);
      return; // past-day rejected (FR-011)
    }
    if (targetDate == today) {
      _categorize(c, id); // today-drop categorization (FR-010)
      return;
    }
    c.reschedule(id, targetDate); // valid future reschedule
  }

  void _categorize(WeeklyController c, String id) {
    Get.defaultDialog(
      title: 'تصنيف المهمة',
      content: Column(
        children: <Widget>[
          ElevatedButton(
            onPressed: () {
              Get.back();
              c.categorizeToday(id, defaultTimeFor(TaskCategory.morningDeepWork));
            },
            child: const Text('تركيز صباحي'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              c.categorizeToday(id, defaultTimeFor(TaskCategory.eveningDeepWork));
            },
            child: const Text('تركيز مسائي'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              c.categorizeToday(id, defaultTimeFor(TaskCategory.specificTime));
            },
            child: const Text('وقت محدد'),
          ),
        ],
      ),
    );
  }

  void _handleDelete(WeeklyController c, WeeklyItem item) {
    if (item.isDraft) {
      c.deleteDraft(item.draft!.id);
    } else {
      c.deleteTask(item.task!.id);
    }
  }

  String _todayPlus(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
