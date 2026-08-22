// TodayPage - Main Today view with hourly timeline and deep work blocks

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/task_status.dart';
import '../widgets/hourly_timeline.dart';
import '../widgets/deep_work_block.dart';
import '../widgets/empty_state.dart';
import '../controllers/today_controller.dart';
import '../controllers/deep_work_schedule_controller.dart';

/// Today page showing hourly timeline and deep work blocks
class TodayPage extends GetView<TodayController> {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed('/task/add'),
        child: const Icon(Icons.add),
      ),
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            title: GetBuilder<TodayController>(
              builder: (c) {
                final dw = Get.find<DeepWorkScheduleController>();
                return Text(_getFormattedDate());
              },
            ),
            centerTitle: true,
            floating: true,
            snap: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => Get.toNamed('/task/add'),
              ),
            ],
          ),
          // Content
          SliverToBoxAdapter(
            child: GetBuilder<TodayController>(
              builder: (c) {
                final dw = Get.find<DeepWorkScheduleController>();
                return _buildContent(c, dw);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TodayController c, DeepWorkScheduleController dw) {
    if (c.isLoading && dw.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    final hasTasks = c.tasks.any((t) => t.status == TaskStatus.pending);
    final hasDeepWork = dw.blocks.any((b) => b.sessions.isNotEmpty);

    if (!hasTasks && !hasDeepWork) {
      return TodayEmptyState(
        onAddTask: () => Get.toNamed('/task/add'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Deep work blocks
        if (dw.blocks.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'كتل التركيز',
              style: AppTextStyles.titleLarge,
            ),
          ),
          ...dw.blocks.map((block) => DeepWorkBlock(block: block)),
          const SizedBox(height: 16),
        ],
        // Specific-time tasks
        if (hasTasks) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'المهام المحددة بالوقت',
              style: AppTextStyles.titleLarge,
            ),
          ),
          const HourlyTimeline(),
        ],
        const SizedBox(height: 100), // Space for FAB
      ],
    );
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    const days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    return '${days[now.weekday % 7]}، ${now.day} ${months[now.month - 1]}';
  }
}