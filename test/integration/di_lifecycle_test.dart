import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Validates the GetX DI mechanism my route-scoped-binding fix depends on.
///
/// Symptom being fixed: the old global `Get.lazyPut<TaskAddController>` was
/// deleted by SmartManagement on route pop (fenix=false), so the 2nd open's
/// `GetBuilder` found `isRegistered==false` and crashed with
/// "Null check operator used on a null value".
///
/// The fix moves registration into the route's `BindingsBuilder`, so on every
/// (re)navigation the binding re-runs `lazyPut` and a fresh instance is found.
/// This test proves that after a `delete` (route pop) a re-run `lazyPut` +
/// `find` yields a NEW instance — i.e. the 2nd open gets a live controller.
class _Dummy extends GetxController {}

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() => Get.reset());

  test('route-style lazyPut recreates controller after route-pop delete', () {
    // 1) First navigation: binding runs, controller created.
    Get.lazyPut<_Dummy>(() => _Dummy());
    final first = Get.find<_Dummy>();
    expect(first, isNotNull);

    // 2) Route popped: SmartManagement deletes the instance (fenix=false).
    Get.delete<_Dummy>();
    expect(Get.isRegistered<_Dummy>(), isFalse,
        reason: 'after pop the controller must be gone (matches old behavior)');

    // 3) Second navigation: the route binding re-runs lazyPut, then the
    //    page's GetBuilder calls find() and MUST get a fresh live instance
    //    (this is the line that previously crashed with a null check).
    Get.lazyPut<_Dummy>(() => _Dummy());
    final second = Get.find<_Dummy>();
    expect(second, isNotNull,
        reason: '2nd open must find a controller (no null-check crash)');
    expect(identical(first, second), isFalse,
        reason: 'a fresh instance is expected per open');
  });
}
