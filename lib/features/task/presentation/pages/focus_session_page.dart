import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/glass_container.dart';
import '../controllers/focus_session_controller.dart';

/// Focus session screen (US2). Shows the 25/5 countdown and explicit
/// complete/fail confirmation (FR-007 — no auto-completion).
class FocusSessionPage extends StatelessWidget {
  const FocusSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('جلسة تركيز')),
      body: GetBuilder<FocusSessionController>(
        builder: (c) => Center(
          child: GlassContainer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(c.isBreak ? 'استراحة' : 'تركيز',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Text(c.clock,
                    style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        fontFeatures: [FontFeature.tabularFigures()])),
                const SizedBox(height: 24),
                if (c.finished) ...<Widget>[
                  const Text('انتهت الجلسة — أكّد النتيجة'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      ElevatedButton(
                        onPressed: c.confirmComplete,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF43A047)),
                        child: const Text('مكتملة'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: c.confirmFail,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent),
                        child: const Text('فشلت'),
                      ),
                    ],
                  ),
                ] else
                  const Text('ركز حتى انتهاء المؤقّت'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
