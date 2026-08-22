// FocusSessionPage - Focus session with 25/5 Pomodoro timer

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/deep_work_session.dart';
import '../controllers/focus_session_controller.dart';

/// Focus session page with 25/5 timer
class FocusSessionPage extends GetView<FocusSessionController> {
  const FocusSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.arguments as DeepWorkSession?;

    if (session != null) {
      controller.startSession(session);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          controller.confirmFail();
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('جلسة تركيز'),
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitConfirmation(),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return GetBuilder<FocusSessionController>(
      builder: (c) {
        if (c.session == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final currentSession = c.session!;
        final progress = c.isBreak
            ? 1.0 - (c.remainingSeconds / (5 * 60))
            : 1.0 - (c.remainingSeconds / (25 * 60));

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSessionTitle(c, currentSession),
                const SizedBox(height: 48),
                _buildTimerCircle(c, progress),
                const SizedBox(height: 48),
                _buildControls(c),
                const SizedBox(height: 24),
                _buildCompleteButtons(c),
              ],
            ),
          ),
        );
      },
    );
    
  }

  Widget _buildSessionTitle(FocusSessionController c, DeepWorkSession session) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 32),
      child: Column(
        children: [
          Obx(() => Icon(
            c.isBreak
                ? Icons.coffee_outlined
                : Icons.timer_outlined,
            size: 48,
            color: c.isBreak
                ? AppColors.specificTimeTask
                : AppColors.morningBlock,
          )),
          const SizedBox(height: 16),
          Text(
            session.title,
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          if (session.description != null && session.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              session.description!,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimerCircle(FocusSessionController c, double progress) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 280,
          height: 280,
          child: Obx(() => CircularProgressIndicator(
            value: c.isBreak
                ? 1.0 - (c.remainingSeconds / (5 * 60))
                : 1.0 - (c.remainingSeconds / (25 * 60)),
            strokeWidth: 12,
            backgroundColor: GlassColors.surface,
            valueColor: AlwaysStoppedAnimation<Color>(
              c.isBreak
                  ? AppColors.specificTimeTask
                  : AppColors.morningBlock,
            ),
          )),
        ),
        Column(
          children: [
            Obx(() => Text(
              c.phaseLabel,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            )),
            const SizedBox(height: 8),
            Obx(() => Text(
              c.formattedTime,
              style: AppTextStyles.headlineLarge.copyWith(
                fontSize: 72,
                fontWeight: FontWeight.w300,
                fontFamily: 'monospace',
              ),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildControls(FocusSessionController c) {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlassContainer(
          onTap: c.pauseResume,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                c.isRunning
                    ? Icons.pause
                    : Icons.play_arrow,
                color: AppColors.onSurface,
              ),
              const SizedBox(width: 8),
              Text(
                c.isRunning ? 'إيقاف' : 'استئناف',
                style: AppTextStyles.labelLarge,
              ),
            ],
          ),
        ),
      ],
    ));
  }

  Widget _buildCompleteButtons(FocusSessionController c) {
    return Obx(() {
      if (!c.isRunning && c.remainingSeconds == 0) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: c.confirmFail,
                icon: const Icon(Icons.cancel),
                label: const Text('فاشل'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.failed,
                  side: const BorderSide(color: AppColors.failed),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: c.confirmComplete,
                icon: const Icon(Icons.check_circle),
                label: const Text('مكتمل'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.completed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }

  void _showExitConfirmation() {
    Get.dialog(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('الخروج من الجلسة؟', style: AppTextStyles.titleLarge),
            const SizedBox(height: 8),
            Text(
              'سيتم اعتبار الجلسة فاشلة إذا خرجت الآن',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text('البقاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      controller.confirmFail();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.failed,
                    ),
                    child: const Text('الخروج'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}