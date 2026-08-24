import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../../core/di/injection.dart';
import '../../features/task/data/models/task_model.dart';
import '../../features/task/data/models/weekly_draft_model.dart';
import '../../features/task/presentation/bindings/task_binding.dart';

/// Global/initial binding (constitution Principle V): wires the task
/// infrastructure (datasource + repositories) once the Hive boxes are open in
/// [main], then composes [TaskBinding] so every use-case and controller is
/// registered exactly once for the whole app — including the inline Today and
/// Weekly pages hosted by [AppShell].
class AppBinding extends Bindings {
  final Box<TaskModel> tasksBox;
  final Box<WeeklyDraftModel> draftsBox;

  AppBinding(this.tasksBox, this.draftsBox);

  @override
  void dependencies() {
    registerTaskInfrastructure(tasksBox, draftsBox);
    TaskBinding().dependencies();
  }
}
