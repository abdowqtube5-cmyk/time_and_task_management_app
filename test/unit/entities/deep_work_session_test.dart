import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

void main() {
  group('DeepWorkSession', () {
    const validSession = DeepWorkSession(
      id: 'session-1',
      title: 'Deep Work Session',
      description: 'Focus on important work',
      status: TaskStatus.pending,
    );

    test('should create a valid session entity', () {
      expect(validSession.id, 'session-1');
      expect(validSession.title, 'Deep Work Session');
      expect(validSession.description, 'Focus on important work');
      expect(validSession.status, TaskStatus.pending);
    });

    test('should validate a valid session', () {
      expect(validSession.isValid, true);
      expect(validSession.validationErrors, isEmpty);
    });

    test('should reject empty title', () {
      const session = DeepWorkSession(
        id: 'session-1',
        title: '',
        status: TaskStatus.pending,
      );
      expect(session.isValid, false);
      expect(session.validationErrors, contains('Title cannot be empty'));
    });

    test('should copy with updated fields', () {
      final updated = validSession.copyWith(
        title: 'Updated Session',
        status: TaskStatus.completed,
      );
      expect(updated.title, 'Updated Session');
      expect(updated.status, TaskStatus.completed);
      expect(updated.id, validSession.id);
      expect(updated.description, validSession.description);
    });
  });
}