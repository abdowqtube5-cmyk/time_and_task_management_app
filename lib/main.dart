import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/bindings/app_binding.dart';
import 'app/pages/app_shell.dart';
import 'app/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/task/data/models/task_model.dart';
import 'features/task/data/models/weekly_draft_model.dart';

/// App entrypoint.
///
/// Wires offline-first Hive storage (Principle VII), then registers the full DI
/// graph via [AppBinding] and launches a GetX app with RTL locale (Principle VIII).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Precaution for low-end devices: the glassmorphism blur ([BackdropFilter])
  // is GPU-expensive. It is OFF by default; flip to `true` on a capable phone
  // for the full blurred-glass effect.
  AppGlass.enableBlur = false;

  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(WeeklyDraftModelAdapter());

  final tasksBox = await Hive.openBox<TaskModel>('tasks');
  final draftsBox = await Hive.openBox<WeeklyDraftModel>('weeklyDrafts');

  runApp(
    GetMaterialApp(
      title: 'إدارة الوقت والمهام',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightOnDark,
      initialBinding: AppBinding(tasksBox, draftsBox),
      home: const AppShell(),
      getPages: AppRoutes.pages,
      locale: const Locale('ar'), // RTL by default for Arabic users (Principle VIII)
      fallbackLocale: const Locale('ar'),
    ),
  );
}
