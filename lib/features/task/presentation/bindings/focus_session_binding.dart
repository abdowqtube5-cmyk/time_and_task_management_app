// FocusSessionBinding - Dependency Injection Binding (Constitution Principle V)

import 'package:get/get.dart';
import '../controllers/focus_session_controller.dart';

/// Binding for FocusSession feature
class FocusSessionBinding extends Bindings {
  @override
  void dependencies() {
    // Controllers
    Get.lazyPut<FocusSessionController>(
      () => FocusSessionController(),
      fenix: true,
    );
  }
}