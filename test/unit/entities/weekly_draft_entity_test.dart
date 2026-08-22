import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';

void main() {
  group('WeeklyDraftEntity', () {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
    final dayAfterTomorrow = DateTime.now().add(const Duration(days: 2));
    final dayAfterTomorrowStr = '${dayAfterTomorrow.year}-${dayAfterTomorrow.month.toString().padLeft(2, '0')}-${dayAfterTomorrow.day.toString().padLeft(2, '0')}';
    
    final validDraft = WeeklyDraftEntity(
      id: 'draft-1',
      title: 'Future Task',
      targetDate: tomorrowStr,
      createdAt: DateTime.now().toIso8601String(),
    );

    test('should create a valid draft entity', () {
      expect(validDraft.id, 'draft-1');
      expect(validDraft.title, 'Future Task');
      expect(validDraft.targetDate, tomorrowStr);
      expect(validDraft.createdAt, isNotEmpty);
    });

    test('should validate a valid draft', () {
      expect(validDraft.isValid, true);
      expect(validDraft.validationErrors, isEmpty);
    });

    test('should reject empty title', () {
      final draft = WeeklyDraftEntity(
        id: 'draft-1',
        title: '',
        targetDate: tomorrowStr,
        createdAt: DateTime.now().toIso8601String(),
      );
      expect(draft.isValid, false);
      expect(draft.validationErrors, contains('Title cannot be empty'));
    });

    test('should reject past target date', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      
      final draft = WeeklyDraftEntity(
        id: 'draft-1',
        title: 'Future Task',
        targetDate: yesterdayStr,
        createdAt: DateTime.now().toIso8601String(),
      );
      expect(draft.isValid, false);
      expect(draft.validationErrors, contains('Target date must be in the future'));
    });

    test('should reject invalid createdAt format', () {
      final draft = WeeklyDraftEntity(
        id: 'draft-1',
        title: 'Future Task',
        targetDate: tomorrowStr,
        createdAt: 'invalid-date',
      );
      expect(draft.isValid, false);
      expect(draft.validationErrors, contains('Created at must be valid ISO-8601'));
    });

    test('should copy with updated fields', () {
      final updated = validDraft.copyWith(
        title: 'Updated Task',
        targetDate: dayAfterTomorrowStr,
      );
      expect(updated.title, 'Updated Task');
      expect(updated.targetDate, dayAfterTomorrowStr);
      expect(updated.id, validDraft.id);
      expect(updated.createdAt, validDraft.createdAt);
    });
  });
}