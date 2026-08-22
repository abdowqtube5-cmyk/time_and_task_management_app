// WeeklyPage - Weekly view with drag-and-drop reschedule

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/weekly_grid.dart';
import '../widgets/empty_state.dart';
import '../controllers/weekly_controller.dart';

/// Weekly page showing scheduled tasks and drafts with drag-and-drop
class WeeklyPage extends GetView<WeeklyController> {
  const WeeklyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed('/task/add'),
        child: const Icon(Icons.add),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('الأسبوع'),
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
          SliverToBoxAdapter(
            child: GetBuilder<WeeklyController>(
              builder: (c) {
                if (c.isLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (c.weeklyItems.isEmpty) {
                  return WeeklyEmptyState(onAddTask: () => Get.toNamed('/task/add'));
                }

                return const WeeklyGrid();
              },
            ),
          ),
        ],
      ),
    );
  }
}