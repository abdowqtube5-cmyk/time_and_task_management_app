import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';

void main() {
  group('TaskStatus', () {
    test('should have correct values', () {
      expect(TaskStatus.pending.value, 'pending');
      expect(TaskStatus.completed.value, 'completed');
      expect(TaskStatus.failed.value, 'failed');
    });

    test('should parse from string', () {
      expect(TaskStatus.fromString('pending'), TaskStatus.pending);
      expect(TaskStatus.fromString('completed'), TaskStatus.completed);
      expect(TaskStatus.fromString('failed'), TaskStatus.failed);
    });

    test('should throw on invalid string', () {
      expect(() => TaskStatus.fromString('invalid'), throwsArgumentError);
    });

    test('should have correct display names', () {
      expect(TaskStatus.pending.displayName, 'قيد الانتظار');
      expect(TaskStatus.completed.displayName, 'مكتمل');
      expect(TaskStatus.failed.displayName, 'فاشل');
    });

    test('should have correct color values', () {
      expect(TaskStatus.pending.colorValue, 0xFF2196F3);
      expect(TaskStatus.completed.colorValue, 0xFF4CAF50);
      expect(TaskStatus.failed.colorValue, 0xFFF44336);
    });
  });

  group('BlockPeriod', () {
    test('should have correct values', () {
      expect(BlockPeriod.morning.value, 'morning');
      expect(BlockPeriod.evening.value, 'evening');
    });

    test('should parse from string', () {
      expect(BlockPeriod.fromString('morning'), BlockPeriod.morning);
      expect(BlockPeriod.fromString('evening'), BlockPeriod.evening);
    });

    test('should throw on invalid string', () {
      expect(() => BlockPeriod.fromString('invalid'), throwsArgumentError);
    });

    test('should have correct display names', () {
      expect(BlockPeriod.morning.displayName, 'صباحي');
      expect(BlockPeriod.evening.displayName, 'مسائي');
    });

    test('should have correct default times', () {
      expect(BlockPeriod.morning.defaultStartTime, '08:00');
      expect(BlockPeriod.morning.defaultEndTime, '12:00');
      expect(BlockPeriod.evening.defaultStartTime, '20:00');
      expect(BlockPeriod.evening.defaultEndTime, '23:00');
    });

    test('should have correct color values', () {
      expect(BlockPeriod.morning.colorValue, 0xFF4CAF50); // Green
      expect(BlockPeriod.evening.colorValue, 0xFF9C27B0); // Purple
    });
  });
}