import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_status.dart';

/// Morning/evening deep-work phase card, drawn *inside* the hourly grid at a
/// fixed pixel position/height computed by [HourlyTimeline] (its own time
/// span, not each task's individual time). Visually: a soft glowing,
/// semi-transparent card in the phase color — matches the reference "Today
/// View" design — listing its tasks with a per-task "start focus" action.
class DeepWorkBlock extends StatelessWidget {
  final String label;
  final String rangeLabel;
  final Color color;
  final List<TaskEntity> tasks;
  final void Function(TaskEntity) onStart;
  final void Function(TaskEntity) onComplete;

  const DeepWorkBlock({
    super.key,
    required this.label,
    required this.rangeLabel,
    required this.color,
    required this.tasks,
    required this.onStart,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.35), width: 1.2),
        boxShadow: AppTheme.glow(color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 2),
          Text(rangeLabel,
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 10),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final t = tasks[i];
                final done = t.status != TaskStatus.pending;
                return Row(
                  children: <Widget>[
                    InkWell(
                      onTap: done ? null : () => onComplete(t),
                      borderRadius: BorderRadius.circular(20),
                      child: Icon(
                        done ? Icons.check_circle : Icons.circle_outlined,
                        size: 18,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(done ? 0.5 : 0.92),
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (!done)
                      InkWell(
                        onTap: () => onStart(t),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'بدء',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}