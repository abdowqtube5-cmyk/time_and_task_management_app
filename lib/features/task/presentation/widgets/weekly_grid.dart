import 'package:flutter/material.dart';

import '../../../../core/widgets/glass_container.dart';
import '../../domain/repositories/weekly_draft_repository.dart';

/// Weekly board with drag-and-drop rescheduling (FR-013, research Decision 6).
///
/// Renders one [DragTarget] per day (today + a forward window, plus any day that
/// already has an item). Each concrete task card is a [LongPressDraggable];
/// drafts are shown (and deletable) but are not drag-rescheduled. Dropping a
/// card onto a day calls [onDrop] so the page can apply the today/same-day/
/// past-day rules.
class WeeklyGrid extends StatelessWidget {
  final List<WeeklyItem> items;
  final void Function(WeeklyItem item, String targetDate) onDrop;
  final void Function(WeeklyItem item) onDelete;

  const WeeklyGrid({
    super.key,
    required this.items,
    required this.onDrop,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dates = _dayColumns();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: dates.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final date = dates[i];
        final dayItems =
            items.where((it) => _dateOf(it) == date).toList();
        return DragTarget<WeeklyItem>(
          onWillAccept: (data) => data != null && !data.isDraft,
          onAccept: (item) => onDrop(item, date),
          builder: (ctx, _, __) => GlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(_label(date),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                if (dayItems.isEmpty)
                  const Text('—', style: TextStyle(color: Colors.white54))
                else
                  ...dayItems.map((it) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: it.isDraft
                            ? _card(it, draggable: false)
                            : _card(it, draggable: true),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _card(WeeklyItem it, {required bool draggable}) {
    final title = _titleOf(it);
    final body = GlassContainer(
      fill: it.isDraft
          ? Colors.white.withOpacity(0.12)
          : Colors.white.withOpacity(0.2),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title)),
          IconButton(
            onPressed: () => onDelete(it),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'حذف',
          ),
        ],
      ),
    );
    if (!draggable) return body;
    return LongPressDraggable<WeeklyItem>(
      data: it,
      feedback: SizedBox(width: 240, child: body),
      childWhenDragging: Opacity(opacity: 0.4, child: body),
      child: body,
    );
  }

  List<String> _dayColumns() {
    final set = <String>{};
    final now = DateTime.now();
    for (var d = 0; d < 14; d++) {
      final day = now.add(Duration(days: d));
      set.add(_key(day));
    }
    for (final it in items) {
      set.add(_dateOf(it));
    }
    final list = set.toList()..sort();
    return list;
  }

  String _dateOf(WeeklyItem it) => it.task?.date ?? it.draft!.targetDate;
  String _titleOf(WeeklyItem it) => it.task?.title ?? it.draft!.title;
  String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String _label(String key) {
    final today = _key(DateTime.now());
    if (key == today) return 'اليوم  ($key)';
    return key;
  }
}
