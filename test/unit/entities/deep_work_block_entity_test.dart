import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';

void main() {
  group('DeepWorkBlockEntity', () {
    final session1 = DeepWorkSession(
      id: 'session-1',
      title: 'Session 1',
      status: TaskStatus.pending,
    );
    final session2 = DeepWorkSession(
      id: 'session-2',
      title: 'Session 2',
      status: TaskStatus.completed,
    );

    final validBlock = DeepWorkBlockEntity(
      id: 'block-1',
      date: '2026-01-15',
      period: BlockPeriod.morning,
      startTime: '08:00',
      endTime: '12:00',
      sessions: [session1, session2],
    );

    test('should create a valid block entity', () {
      expect(validBlock.id, 'block-1');
      expect(validBlock.date, '2026-01-15');
      expect(validBlock.period, BlockPeriod.morning);
      expect(validBlock.startTime, '08:00');
      expect(validBlock.endTime, '12:00');
      expect(validBlock.sessions.length, 2);
    });

    test('should validate a valid block', () {
      expect(validBlock.isValid, true);
      expect(validBlock.validationErrors, isEmpty);
    });

    test('should reject invalid date format', () {
      const block = DeepWorkBlockEntity(
        id: 'block-1',
        date: '15-01-2026',
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [],
      );
      expect(block.isValid, false);
      expect(block.validationErrors, contains('Date must be in YYYY-MM-DD format'));
    });

    test('should reject invalid time range (start >= end)', () {
      const block = DeepWorkBlockEntity(
        id: 'block-1',
        date: '2026-01-15',
        period: BlockPeriod.morning,
        startTime: '12:00',
        endTime: '08:00',
        sessions: [],
      );
      expect(block.isValid, false);
      expect(block.validationErrors, contains('Start time must be before end time'));
    });

    test('should add a session', () {
      final newSession = DeepWorkSession(
        id: 'session-3',
        title: 'Session 3',
        status: TaskStatus.pending,
      );
      final updated = validBlock.addSession(newSession);
      expect(updated.sessions.length, 3);
      expect(updated.sessions.last.id, 'session-3');
    });

    test('should update a session', () {
      final updatedSession = session1.copyWith(status: TaskStatus.completed);
      final updated = validBlock.updateSession(updatedSession);
      expect(updated.sessions.first.status, TaskStatus.completed);
    });

    test('should remove a session', () {
      final updated = validBlock.removeSession('session-1');
      expect(updated.sessions.length, 1);
      expect(updated.sessions.first.id, 'session-2');
    });

    test('should get a session by id', () {
      final session = validBlock.getSession('session-1');
      expect(session, isNotNull);
      expect(session!.id, 'session-1');
      
      final notFound = validBlock.getSession('non-existent');
      expect(notFound, isNull);
    });

    test('should copy with updated fields', () {
      final updated = validBlock.copyWith(
        date: '2026-01-16',
        period: BlockPeriod.evening,
      );
      expect(updated.date, '2026-01-16');
      expect(updated.period, BlockPeriod.evening);
      expect(updated.id, validBlock.id);
      expect(updated.sessions.length, 2);
    });
  });
}