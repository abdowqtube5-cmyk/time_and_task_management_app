import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

/// A specific-time task card on the Today timeline (FR-014). Matches the
/// reference "event card" look: rounded corners, a soft glow in
/// [AppTheme.specificTime], a tappable circle to mark complete, and a
/// strike-through once done.
class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;

  const TaskCard({super.key, required this.task, this.onTap, this.onComplete});

  @override
  Widget build(BuildContext context) {
    final done = task.status != TaskStatus.pending;
    final color = AppTheme.specificTime;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.35), width: 1.2),
          boxShadow: AppTheme.glow(color, opacity: 0.22),
        ),
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: done ? null : onComplete,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? color : Colors.transparent,
                  border: Border.all(color: color, width: 2),
                ),
                child: done
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(done ? 0.55 : 0.95),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    '${task.time} • ${_statusLabel(task.status)}',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return 'قيد الانتظار';
      case TaskStatus.completed:
        return 'مكتملة';
      case TaskStatus.failed:
        return 'فشلت';
    }
  }
}