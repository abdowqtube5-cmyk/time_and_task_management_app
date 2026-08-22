// PromoteDraftUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import 'package:get/get.dart';
import '../entities/task_entity.dart';
import '../entities/task_status.dart';

/// Use case for promoting a draft to a task (FR-017)
/// Navigates to task-add screen pre-seeded with the draft's date
class PromoteDraftUseCase {
  PromoteDraftUseCase();

  Future<TaskEntity> call(String draftId) async {
    // The actual task creation happens in TaskAddController
    // This just navigates to the task-add screen with the draftId
    Get.toNamed('/task/add?draftId=$draftId');
    
    // Return a placeholder - the controller will handle actual creation
    return TaskEntity(
      id: draftId,
      title: '',
      description: null,
      date: '',
      time: '00:00',
      status: TaskStatus.pending,
    );
  }
}