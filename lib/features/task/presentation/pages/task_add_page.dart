// TaskAddPage - Page for adding/editing tasks and drafts

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/entities/block_period.dart';
import '../controllers/task_add_controller.dart';

/// Task add page with choice flow: today vs other day, deep-work vs specific-time
class TaskAddPage extends GetView<TaskAddController> {
  const TaskAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة مهمة'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Get.back(),
        ),
      ),
      body: GetBuilder<TaskAddController>(
        builder: (c) {
          if (c.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildBodyChildren(c),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildBodyChildren(TaskAddController c) {
    final children = <Widget>[
      _buildTitleField(c),
      const SizedBox(height: 16),
      _buildDescriptionField(c),
      const SizedBox(height: 24),
      _buildDateChoice(c),
      const SizedBox(height: 16),
      if (!c.isToday) _buildDatePicker(c),
      const SizedBox(height: 24),
      _buildTypeChoice(c),
      const SizedBox(height: 16),
    ];

    if (c.isToday) {
      if (c.isSpecificTime) {
        children.add(_buildTimePicker(c));
      } else {
        children.add(_buildPeriodSelector(c));
      }
    }

    children.add(const SizedBox(height: 32));
    children.add(_buildSaveButton(c));

    return children;
  }

  Widget _buildTitleField(TaskAddController c) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: TextEditingController(text: c.title)
          ..selection = TextSelection.fromPosition(
            TextPosition(offset: c.title.length),
          ),
        onChanged: (value) => c.title = value,
        style: AppTextStyles.titleLarge,
        decoration: InputDecoration(
          hintText: 'عنوان المهمة',
          hintStyle: AppTextStyles.titleLarge.copyWith(color: AppColors.onSurfaceVariant),
          border: InputBorder.none,
        ),
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildDescriptionField(TaskAddController c) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: TextEditingController(text: c.description)
          ..selection = TextSelection.fromPosition(
            TextPosition(offset: c.description.length),
          ),
        onChanged: (value) => c.description = value,
        style: AppTextStyles.bodyLarge,
        decoration: InputDecoration(
          hintText: 'ملاحظات (اختياري)',
          hintStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.onSurfaceVariant),
          border: InputBorder.none,
        ),
        maxLines: 3,
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildDateChoice(TaskAddController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('متى تريد إنجاز هذه المهمة؟', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _buildChoiceCard(
                icon: Icons.today,
                label: 'اليوم',
                subtitle: _getTodayString(c),
                isSelected: c.isToday,
                onTap: () => c.toggleToday(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildChoiceCard(
                icon: Icons.calendar_month,
                label: 'يوم آخر',
                subtitle: 'اختر تاريخاً مستقبلياً',
                isSelected: !c.isToday,
                onTap: () => c.toggleToday(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChoiceCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      color: isSelected ? AppColors.morningBlock.withValues(alpha: 0.2) : null,
      borderColor: isSelected ? AppColors.morningBlock : null,
      borderWidth: isSelected ? 2 : 1,
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Icon(icon, size: 32, color: isSelected ? AppColors.morningBlock : AppColors.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.titleMedium.copyWith(color: isSelected ? AppColors.morningBlock : AppColors.onSurface)),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildDatePicker(TaskAddController c) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('اختر التاريخ', style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _showDatePicker(c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: GlassColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: GlassColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  GetBuilder<TaskAddController>(
                    builder: (c) => Text(
                      c.selectedDate.isEmpty ? _getTodayString(c) : _formatDate(c.selectedDate),
                      style: AppTextStyles.bodyLarge,
                    ),
                  ),
                  const Icon(Icons.calendar_today, color: AppColors.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChoice(TaskAddController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(c.isToday ? 'نوع المهمة' : 'نوع المسودة', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _buildChoiceCard(
                icon: Icons.timer,
                label: 'وقت محدد',
                subtitle: 'مهمة في وقت معين',
                isSelected: c.isSpecificTime,
                onTap: () => c.toggleType(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildChoiceCard(
                icon: Icons.wb_sunny_outlined,
                label: 'تركيز عميق',
                subtitle: 'كتلة صباحية أو مسائية',
                isSelected: !c.isSpecificTime,
                onTap: () => c.toggleType(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimePicker(TaskAddController c) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('اختر الوقت', style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _showTimePicker(c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: GlassColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: GlassColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  GetBuilder<TaskAddController>(
                    builder: (c) => Text(
                      c.selectedTime.isEmpty ? '09:00' : c.selectedTime,
                      style: AppTextStyles.bodyLarge.copyWith(fontSize: 24, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.access_time, color: AppColors.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(TaskAddController c) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('اختر الفترة', style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _buildPeriodOption(
                  c: c,
                  period: BlockPeriod.morning,
                  isSelected: c.selectedPeriod == BlockPeriod.morning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPeriodOption(
                  c: c,
                  period: BlockPeriod.evening,
                  isSelected: c.selectedPeriod == BlockPeriod.evening,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodOption({
    required TaskAddController c,
    required BlockPeriod period,
    required bool isSelected,
  }) {
    final periodColor = Color(period.colorValue);
    return GestureDetector(
      onTap: () => c.setPeriod(period),
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        color: isSelected ? periodColor.withValues(alpha: 0.2) : null,
        borderColor: isSelected ? periodColor : null,
        borderWidth: isSelected ? 2 : 1,
        child: Column(
          children: <Widget>[
            Icon(period == BlockPeriod.morning ? Icons.wb_sunny : Icons.nights_stay, size: 32, color: isSelected ? periodColor : AppColors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(period.displayName, style: AppTextStyles.titleMedium.copyWith(color: isSelected ? periodColor : AppColors.onSurface)),
            const SizedBox(height: 4),
            Text('${period.defaultStartTime} - ${period.defaultEndTime}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(TaskAddController c) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: c.title.trim().isEmpty ? null : c.saveTask,
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        child: GetBuilder<TaskAddController>(
          builder: (c) => c.isLoading
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('حفظ'),
        ),
      ),
    );
  }

  void _showDatePicker(TaskAddController c) {
    showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: ColorScheme.dark(
          primary: AppColors.morningBlock, surface: AppColors.surface, onSurface: AppColors.onSurface)),
        child: child!,
      ),
    ).then((pickedDate) {
      if (pickedDate != null) {
        c.selectedDate = '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
        c.update();
      }
    });
  }

  void _showTimePicker(TaskAddController c) {
    TimeOfDay initialTime = TimeOfDay(
      hour: int.parse(c.selectedTime.isEmpty ? '09' : c.selectedTime.split(':')[0]),
      minute: int.parse(c.selectedTime.isEmpty ? '00' : c.selectedTime.split(':')[1]),
    );
    showTimePicker(
      context: Get.context!,
      initialTime: initialTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(timePickerTheme: TimePickerThemeData(
          backgroundColor: AppColors.surface,
          hourMinuteTextColor: AppColors.onSurface,
          dayPeriodTextColor: AppColors.onSurface,
          dialHandColor: AppColors.morningBlock,
          dialBackgroundColor: GlassColors.surface,
        )),
        child: child!,
      ),
    ).then((pickedTime) {
      if (pickedTime != null) {
        c.selectedTime = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
        c.update();
      }
    });
  }

  String _getTodayString(TaskAddController c) {
    final now = DateTime.now();
    const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    return '${now.day} ${months[now.month - 1]}';
  }

  String _formatDate(String date) {
    final dt = DateTime.parse(date);
    const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}