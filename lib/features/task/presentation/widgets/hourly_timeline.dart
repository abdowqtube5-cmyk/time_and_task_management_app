import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/task_entity.dart';
import 'deep_work_block.dart';
import 'task_card.dart';
import 'task_category.dart';

/// Hourly Today timeline (FR-014).
///
/// Renders as one continuous calendar grid — hour lines on the right (RTL),
/// events positioned absolutely over them by pixel offset. Deep-work phases
/// (morning/evening) are NOT a separate section anymore: they are drawn as a
/// single glowing card spanning their fixed hour range *inside* the same
/// grid as the specific-time tasks (see reference "Today View" design).
/// Dragging a specific-time card onto another hour row re-times it via
/// [onRetime] (FR-019); tasks sharing an hour split that hour's slot (FR-022).
class HourlyTimeline extends StatelessWidget {
  final List<TaskEntity> tasks;
  final void Function(String taskId, String newTime) onRetime;
  final void Function(TaskEntity) onStartFocus;
  final void Function(TaskEntity) onComplete;

  const HourlyTimeline({
    super.key,
    required this.tasks,
    required this.onRetime,
    required this.onStartFocus,
    required this.onComplete,
  });

  static const double rowHeight = 72.0;
  static const double labelColWidth = 52.0;

  // Fixed visual span for each deep-work phase — mirrors the classification
  // windows in task_category.dart, but expressed as a start/end pair so the
  // block can be drawn as one continuous card (06:00–12:00 / 17:00–21:00),
  // independent of which exact minute a task inside it is set to.
  static const int morningStart = 6, morningEnd = 12;
  static const int eveningStart = 17, eveningEnd = 21;

  @override
  Widget build(BuildContext context) {
    final morning = <TaskEntity>[];
    final evening = <TaskEntity>[];
    final specific = <TaskEntity>[];
    for (final t in tasks) {
      switch (classifyTask(t)) {
        case TaskCategory.morningDeepWork:
          morning.add(t);
        case TaskCategory.eveningDeepWork:
          evening.add(t);
        case TaskCategory.specificTime:
          specific.add(t);
      }
    }

    // Visible hour window: tight around whatever actually has content, with
    // one hour of breathing room on each side (this page is only reached
    // when tasks.isNotEmpty — TodayPage shows EmptyState otherwise).
    final hoursInPlay = <int>{
      for (final t in specific) _hour(t.time),
      if (morning.isNotEmpty) ...<int>[morningStart, morningEnd - 1],
      if (evening.isNotEmpty) ...<int>[eveningStart, eveningEnd - 1],
    };
    final startHour =
        (hoursInPlay.reduce((a, b) => a < b ? a : b) - 1).clamp(0, 23);
    final endHour =
        (hoursInPlay.reduce((a, b) => a > b ? a : b) + 1).clamp(0, 23);
    final hourCount = endHour - startHour + 1;
    final totalHeight = hourCount * rowHeight;

    // Group specific-time tasks by hour so simultaneous tasks share their
    // hour's slot instead of overlapping each other.
    final byHour = <int, List<TaskEntity>>{};
    for (final t in specific) {
      byHour.putIfAbsent(_hour(t.time), () => <TaskEntity>[]).add(t);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: totalHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Hour label column (sits on the right under RTL).
            SizedBox(
              width: labelColWidth,
              height: totalHeight,
              child: Stack(
                children: <Widget>[
                  for (int h = startHour; h <= endHour; h++)
                    Positioned(
                      top: (h - startHour) * rowHeight,
                      right: 0,
                      left: 0,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${_pad(h)}:00',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Grid lines + event cards.
            Expanded(
              child: SizedBox(
                height: totalHeight,
                child: Stack(
                  children: <Widget>[
                    for (int h = startHour; h <= endHour; h++)
                      Positioned(
                        top: (h - startHour) * rowHeight,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 1,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    if (morning.isNotEmpty)
                      Positioned(
                        top: (morningStart - startHour) * rowHeight,
                        left: 0,
                        right: 0,
                        height: (morningEnd - morningStart) * rowHeight - 8,
                        child: DeepWorkBlock(
                          label: 'تركيز صباحي',
                          rangeLabel:
                              '${_pad(morningStart)}:00 - ${_pad(morningEnd)}:00',
                          color: AppTheme.morningDeepWork,
                          tasks: morning,
                          onStart: onStartFocus,
                          onComplete: onComplete,
                        ),
                      ),
                    if (evening.isNotEmpty)
                      Positioned(
                        top: (eveningStart - startHour) * rowHeight,
                        left: 0,
                        right: 0,
                        height: (eveningEnd - eveningStart) * rowHeight - 8,
                        child: DeepWorkBlock(
                          label: 'تركيز مسائي',
                          rangeLabel:
                              '${_pad(eveningStart)}:00 - ${_pad(eveningEnd)}:00',
                          color: AppTheme.eveningDeepWork,
                          tasks: evening,
                          onStart: onStartFocus,
                          onComplete: onComplete,
                        ),
                      ),
                    // Specific-time tasks: every hour row is a drop target.
                    for (int h = startHour; h <= endHour; h++)
                      Positioned(
                        top: (h - startHour) * rowHeight,
                        left: 0,
                        right: 0,
                        height: rowHeight,
                        child: DragTarget<String>(
                          onWillAccept: (data) => data != null,
                          onAccept: (taskId) =>
                              onRetime(taskId, '${_pad(h)}:00'),
                          builder: (ctx, candidate, __) {
                            final hourTasks =
                                byHour[h] ?? const <TaskEntity>[];
                            final highlighted = candidate.isNotEmpty;
                            if (hourTasks.isEmpty) {
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                decoration: BoxDecoration(
                                  color: highlighted
                                      ? AppTheme.specificTime.withOpacity(0.08)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              );
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(
                                color: highlighted
                                    ? AppTheme.specificTime.withOpacity(0.08)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: <Widget>[
                                  for (final t in hourTasks)
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: LongPressDraggable<String>(
                                          data: t.id,
                                          feedback: SizedBox(
                                            width: 260,
                                            child: TaskCard(task: t),
                                          ),
                                          childWhenDragging: Opacity(
                                            opacity: 0.35,
                                            child: TaskCard(task: t),
                                          ),
                                          child: TaskCard(
                                            task: t,
                                            onTap: () => onStartFocus(t),
                                            onComplete: () => onComplete(t),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _hour(String time) => int.tryParse(time.split(':').first) ?? 12;
  String _pad(int h) => h.toString().padLeft(2, '0');
}