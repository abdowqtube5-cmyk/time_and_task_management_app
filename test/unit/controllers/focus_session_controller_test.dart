import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:time_and_task_management_app/features/task/domain/repositories/task_repository.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/complete_task.dart';
import 'package:time_and_task_management_app/features/task/presentation/controllers/focus_session_controller.dart';

/// Stub repository: methods are never invoked in these tests (the controller
/// only stores the use-case), so they are intentionally unimplemented.
class _FakeRepo extends TaskRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() => Get.reset());

  test('focus session starts at 25:00, ticks, and disposes without crashing',
      () async {
    final c = FocusSessionController(CompleteTaskUseCase(_FakeRepo()));
    // Get.put triggers onInit() -> starts the 25/5 Timer.
    Get.put(c);

    expect(c.remaining, 25 * 60);
    expect(c.finished, isFalse);

    // Let the Timer tick at least once while alive (update() must be safe).
    await Future.delayed(const Duration(milliseconds: 1100));
    expect(c.remaining, lessThan(25 * 60));

    // Simulate the route popping: Get.delete() runs onClose() then disposes the
    // controller (which nulls the listener list). A stray tick firing after
    // this used to throw 'Null check operator used on a null value'.
    Get.delete<FocusSessionController>();
    await Future.delayed(const Duration(milliseconds: 1100));

    // No exception means the timer guard (_disposed) prevented the crash.
    expect(true, isTrue);
  });
}
