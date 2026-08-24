import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../../features/task/data/datasources/hive_task_datasource.dart';
import '../../features/task/data/models/task_model.dart';
import '../../features/task/data/models/weekly_draft_model.dart';
import '../../features/task/data/repositories/task_repository_impl.dart';
import '../../features/task/data/repositories/weekly_draft_repository_impl.dart';
import '../../features/task/domain/repositories/task_repository.dart';
import '../../features/task/domain/repositories/weekly_draft_repository.dart';

/// Dependency-injection wiring for the task feature (constitution Principle V).
///
/// Registers the Hive datasource and both repositories as application-lifetime
/// singletons via [Get.put]. Boxes are opened in `main.dart` BEFORE this runs,
/// so the datasource already has a live box. Use-cases and controllers are
/// registered lazily in [TaskBinding] (presentation layer) to keep core free of
/// a presentation dependency.
void registerTaskInfrastructure(
  Box<TaskModel> tasksBox,
  Box<WeeklyDraftModel> draftsBox,
) {
  final datasource = HiveTaskDatasource(tasksBox);
  Get.put<HiveTaskDatasource>(datasource, permanent: true);

  Get.put<TaskRepository>(
    TaskRepositoryImpl(datasource),
    permanent: true,
  );
  Get.put<WeeklyDraftRepository>(
    WeeklyDraftRepositoryImpl(datasource, draftsBox),
    permanent: true,
  );
}
