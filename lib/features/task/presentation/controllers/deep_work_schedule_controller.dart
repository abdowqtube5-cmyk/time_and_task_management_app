// DeepWorkScheduleController - Presentation Controller (Constitution Principle III, VI)

import 'package:get/get.dart';
import '../../domain/usecases/get_deep_work_blocks_usecase.dart';
import '../../domain/usecases/complete_deep_work_session_usecase.dart';
import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/task_status.dart';

/// Controller for Deep Work Schedule
class DeepWorkScheduleController extends GetxController {
  final GetDeepWorkBlocksUseCase getDeepWorkBlocksUseCase;
  final CompleteDeepWorkSessionUseCase completeDeepWorkSessionUseCase;

  DeepWorkScheduleController({
    required this.getDeepWorkBlocksUseCase,
    required this.completeDeepWorkSessionUseCase,
  });

  List<DeepWorkBlockEntity> blocks = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    loadBlocks();
  }

  Future<void> loadBlocks({String? date}) async {
    isLoading = true;
    update();
    try {
      final today = date ?? _today();
      final result = await getDeepWorkBlocksUseCase(today);
      blocks = result;
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> completeSession(String sessionId, TaskStatus status) async {
    await completeDeepWorkSessionUseCase(sessionId, status);
    await loadBlocks();
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}