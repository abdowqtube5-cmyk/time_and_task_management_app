import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/glass_container.dart';
import '../controllers/task_add_controller.dart';

/// Task-add screen (US1): choose today/other-day, pick a time or a target
/// date with Google's Material pickers (shown as tappable input fields),
/// fill details, and save. In promotion mode the screen is pre-seeded with the
/// draft's title/date and only time is collected (FR-017).
class TaskAddPage extends StatelessWidget {
  const TaskAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('إضافة مهمة')),
      body: GetBuilder<TaskAddController>(
        builder: (c) {
          if (c.loading && !c.saved) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (c.saved)
                GlassContainer(
                  child: const Text('تم الحفظ ✔',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              if (!c.saved) ...[
                if (!c.isPromotion) _scopeChooser(c),
                if (c.isToday || c.isPromotion) ...[
                  _typeChooser(c),
                  const SizedBox(height: 12),
                  _timeField(c),
                ],
                if (c.isPromotion)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('التاريخ: ${c.targetDate}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                const SizedBox(height: 12),
                _field('العنوان', c.titleController),
                const SizedBox(height: 12),
                _field('ملاحظات (اختياري)', c.descriptionController),
                const SizedBox(height: 12),
                if (!(c.isToday || c.isPromotion)) _dateField(c),
                if (c.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(c.error!,
                        style: const TextStyle(color: Colors.redAccent)),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: c.loading ? null : c.submit,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: c.loading
                        ? const SizedBox(
                            key: ValueKey(true),
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Text('حفظ', key: ValueKey(false)),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Deep-work vs specific-time mode (FR-005). Selecting a mode also snaps a
  /// sensible default hour; the time field below lets the user refine it.
  Widget _typeChooser(TaskAddController c) => Wrap(
        spacing: 8,
        children: <Widget>[
          _choice('تركيز صباحي', c.type == TaskType.morning,
              () => c.setType(TaskType.morning)),
          _choice('تركيز مسائي', c.type == TaskType.evening,
              () => c.setType(TaskType.evening)),
          _choice('وقت محدد', c.type == TaskType.specific,
              () => c.setType(TaskType.specific)),
        ],
      );

  Widget _scopeChooser(TaskAddController c) => Row(
        children: <Widget>[
          Expanded(
            child: _choice('اليوم', c.scope == AddScope.today,
                () => c.setScope(AddScope.today)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _choice('يوم آخر', c.scope == AddScope.otherDay,
                () => c.setScope(AddScope.otherDay)),
          ),
        ],
      );

  /// Time input field backed by Google's Material [showTimePicker].
  Widget _timeField(TaskAddController c) => GlassContainer(
        child: InkWell(
          onTap: () => _pickTime(c),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                const Icon(Icons.access_time, color: Colors.white70),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('الوقت: ${c.time}',
                      style: const TextStyle(fontSize: 15)),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white70),
              ],
            ),
          ),
        ),
      );

  /// Date input field backed by Google's Material [showDatePicker].
  Widget _dateField(TaskAddController c) => GlassContainer(
        child: InkWell(
          onTap: () => _pickDate(c),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                const Icon(Icons.calendar_today, color: Colors.white70),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    c.targetDate.isEmpty
                        ? 'اختر التاريخ المستهدف'
                        : 'التاريخ: ${c.targetDate}',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white70),
              ],
            ),
          ),
        ),
      );

  Future<void> _pickTime(TaskAddController c) async {
    final parts = c.time.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: Get.context!,
      initialTime: initial,
      helpText: 'اختر الوقت',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx)
              .colorScheme
              .copyWith(brightness: Brightness.dark),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      c.setTime(
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}',
      );
    }
  }

  Future<void> _pickDate(TaskAddController c) async {
    final now = DateTime.now();
    final initial = _parseDate(c.targetDate) ?? now;
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'اختر التاريخ',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx)
              .colorScheme
              .copyWith(brightness: Brightness.dark),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      c.setTargetDate(
        '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}',
      );
    }
  }

  DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    final p = s.split('-');
    if (p.length != 3) return null;
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) => GlassContainer(
        fill: selected ? Colors.white.withOpacity(0.3) : const Color(0x22FFFFFF),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Text(label,
                style: TextStyle(
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ),
        ),
      );

  Widget _field(String label, TextEditingController? controller) {
    return GlassContainer(
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          labelStyle: const TextStyle(color: Colors.white70),
        ),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
