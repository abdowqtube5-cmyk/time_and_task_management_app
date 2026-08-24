import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';

/// Promotion entry point driven by the separate Notification Service (FR-017).
///
/// Per Principle IX the notification MUST NOT write the database: this use-case
/// only navigates to the task-add screen pre-seeded with the draft id (the user
/// then fills time + type and AddTaskUseCase persists the real task). The
/// sequential chaining for multiple drafts on the same day is handled by
/// [TaskAddController] reading remaining drafts via GetDraftsForDateUseCase.
class PromoteDraftUseCase {
  const PromoteDraftUseCase();

  void call(String draftId) {
    // No DB mutation here — navigation only (Principle IX).
    Get.toNamed(
      AppRoutes.taskAdd,
      parameters: <String, String>{AppRoutes.paramDraftId: draftId},
    );
  }
}
