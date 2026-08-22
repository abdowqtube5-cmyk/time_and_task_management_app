import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/pages/app_shell.dart';
import 'features/task/presentation/bindings/task_binding.dart';
import 'features/task/data/datasources/hive_task_datasource.dart';
import 'features/task/data/datasources/hive_weekly_draft_datasource.dart';
import 'features/task/data/datasources/hive_deep_work_block_datasource.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize data sources
  final taskDataSource = HiveTaskDataSource();
  await taskDataSource.init();
  
  final draftDataSource = HiveWeeklyDraftDataSource();
  await draftDataSource.init();
  
  final deepWorkDataSource = HiveDeepWorkBlockDataSource();
  await deepWorkDataSource.init();
  
  // Register data sources in GetX
  Get.put<HiveTaskDataSource>(taskDataSource, permanent: true);
  Get.put<HiveWeeklyDraftDataSource>(draftDataSource, permanent: true);
  Get.put<HiveDeepWorkBlockDataSource>(deepWorkDataSource, permanent: true);
  
  // Initialize task binding (registers repositories)
  TaskBinding().dependencies();
  
  runApp(const AppShell());
}