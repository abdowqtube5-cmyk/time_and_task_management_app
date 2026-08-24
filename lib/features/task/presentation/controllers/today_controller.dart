import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/usecases/complete_task.dart';
import '../../domain/usecases/get_today_tasks.dart';
import '../../domain/usecases/retime_task.dart';

/// Controller for the Today timeline (US2). [GetBuilder] + manual [update()]
/// (no reactive state, Principle III). Reloads after every mutation.
class TodayController extends GetxController {
  final GetTodayTasksUseCase _getTodayTasks;
  final CompleteTaskUseCase _completeTask;
  final RetimeTaskUseCase _retimeTask;

  // Navigation seam (defaults to Get.toNamed). Injected in tests so the
  // re-entrancy guard can be verified without a real navigator.
  final Future<dynamic>? Function(String,
      {bool preventDuplicates, Map<String, String>? parameters})? _navigate;

  TodayController({
    required GetTodayTasksUseCase getTodayTasks,
    required CompleteTaskUseCase completeTask,
    required RetimeTaskUseCase retimeTask,
    Future<dynamic>? Function(String,
            {bool preventDuplicates,
            Map<String, String>? parameters})?
        navigate,
  })  : _getTodayTasks = getTodayTasks,
        _completeTask = completeTask,
        _retimeTask = retimeTask,
        _navigate = navigate ?? Get.toNamed;

  List<TaskEntity> tasks = <TaskEntity>[];
  bool loading = true;
  String? error;

  // Re-entrancy guard: rapid FAB taps must not start overlapping hero
  // transitions (which crash the app with 'multiple heroes share the same
  // tag'). While a navigation is in flight we drop further taps.
  bool _navigating = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onReady() => super.onReady();

  @override
  void onClose() {
    _navigating = false;
    super.onClose();
  }

  /// Open the add-task screen. Guarded so repeated/continuous presses cannot
  /// stack the route or overlap the FAB hero flight.
  void openAddTask() {
    if (_navigating) return;
    _navigating = true;
    final nav = _navigate!(AppRoutes.taskAdd, preventDuplicates: true);
    // The route's future completes when we return (Get.back) from the add
    // screen. The Today tab is kept alive in an IndexedStack, so onInit() does
    // not re-run on return — without this reload the freshly saved task would
    // stay hidden in Hive while the timeline shows stale data.
    (nav ?? Future<dynamic>.value()).whenComplete(() {
      _navigating = false;
      load();
    });
  }

  Future<void> load() async {
    loading = true;
    error = null;
    update();
    try {
      tasks = await _getTodayTasks();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    update();
  }

  Future<void> complete(String id, TaskStatus status) async {
    await _completeTask(id, status);
    await load();
  }

  Future<void> retime(String id, String newTime) async {
    await _retimeTask(id, newTime);
    await load();
  }
}
