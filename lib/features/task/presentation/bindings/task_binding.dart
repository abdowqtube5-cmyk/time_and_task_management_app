// TaskBinding - Dependency Injection Binding (Constitution Principle V)

import 'package:get/get.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/weekly_draft_repository.dart';
import '../../domain/repositories/deep_work_schedule_repository.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/weekly_draft_repository_impl.dart';
import '../../data/repositories/deep_work_schedule_repository_impl.dart';
import '../../data/datasources/hive_task_datasource.dart';
import '../../data/datasources/hive_weekly_draft_datasource.dart';
import '../../data/datasources/hive_deep_work_block_datasource.dart';

/// Main binding for the task feature.
/// Registers all repositories, data sources, and use cases via Get.lazyPut/Get.put
/// as mandated by Constitution Principle V.
class TaskBinding extends Bindings {
  @override
  void dependencies() {
    // Data sources (singletons)
    Get.lazyPut<HiveTaskDataSource>(() => HiveTaskDataSource(), fenix: true);
    Get.lazyPut<HiveWeeklyDraftDataSource>(() => HiveWeeklyDraftDataSource(), fenix: true);
    Get.lazyPut<HiveDeepWorkBlockDataSource>(() => HiveDeepWorkBlockDataSource(), fenix: true);

    // Repositories
    Get.lazyPut<TaskRepository>(
      () => TaskRepositoryImpl(Get.find<HiveTaskDataSource>()),
      fenix: true,
    );
    Get.lazyPut<WeeklyDraftRepository>(
      () => WeeklyDraftRepositoryImpl(Get.find<HiveWeeklyDraftDataSource>()),
      fenix: true,
    );
    Get.lazyPut<DeepWorkScheduleRepository>(
      () => DeepWorkScheduleRepositoryImpl(Get.find<HiveDeepWorkBlockDataSource>()),
      fenix: true,
    );
  }
}