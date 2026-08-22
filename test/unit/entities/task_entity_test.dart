import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

void main() {
  group('TaskEntity', () {
    const validTask = TaskEntity(
      id: 'test-id-1',
      title: 'Test Task',
      description: 'Test Description',
      date: '2026-01-15',
      time: '09:00',
      status: TaskStatus.pending,
    );

    test('should create a valid task entity', () {
      expect(validTask.id, 'test-id-1');
      expect(validTask.title, 'Test Task');
      expect(validTask.description, 'Test Description');
      expect(validTask.date, '2026-01-15');
      expect(validTask.time, '09:00');
      expect(validTask.status, TaskStatus.pending);
    });

    test('should validate a valid task', () {
      expect(validTask.isValid, true);
      expect(validTask.validationErrors, isEmpty);
    });

    test('should reject empty title', () {
      const task = TaskEntity(
        id: 'test-id',
        title: '',
        date: '2026-01-15',
        time: '09:00',
        status: TaskStatus.pending,
      );
      expect(task.isValid, false);
      expect(task.validationErrors, contains('Title cannot be empty'));
    });

    test('should reject invalid date format', () {
      const task = TaskEntity(
        id: 'test-id',
        title: 'Test',
        date: '15-01-2026',
        time: '09:00',
        status: TaskStatus.pending,
      );
      expect(task.isValid, false);
      expect(task.validationErrors, contains('Date must be in YYYY-MM-DD format'));
    });

    test('should reject invalid time format', () {
      const task = TaskEntity(
        id: 'test-id',
        title: 'Test',
        date: '2026-01-15',
        time: '9:00',
        status: TaskStatus.pending,
      );
      expect(task.isValid, false);
      expect(task.validationErrors, contains('Time must be in HH:mm format'));
    });

    test('should reject invalid time values', () {
      const task = TaskEntity(
        id: 'test-id',
        title: 'Test',
        date: '2026-01-15',
        time: '25:00',
        status: TaskStatus.pending,
      );
      expect(task.isValid, false);
      expect(task.validationErrors, contains('Time must be in HH:mm format'));
    });

    test('should copy with updated fields', () {
      final updated = validTask.copyWith(
        title: 'Updated Task',
        status: TaskStatus.completed,
      );
      expect(updated.title, 'Updated Task');
      expect(updated.status, TaskStatus.completed);
      expect(updated.id, validTask.id);
      expect(updated.date, validTask.date);
    });

    test('should be equal when all fields match', () {
      const other = TaskEntity(
        id: 'test-id-1',
        title: 'Test Task',
        description: 'Test Description',
        date: '2026-01-15',
        time: '09:00',
        status: TaskStatus.pending,
      );
      expect(validTask == other, true);
    });
  });
}