import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/complete_deep_work_session_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('CompleteDeepWorkSessionUseCase', () {
    late MockDeepWorkScheduleRepository mockRepository;
    late CompleteDeepWorkSessionUseCase useCase;

    setUp(() {
      mockRepository = MockDeepWorkScheduleRepository();
      useCase = CompleteDeepWorkSessionUseCase(mockRepository);
    });

    test('should mark session as completed', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final block = DeepWorkBlockEntity(
        id: 'block-1',
        date: todayStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [
          DeepWorkSession(id: 's1', title: 'Session 1', status: TaskStatus.pending),
        ],
      );
      mockRepository.addBlockDirect(block);

      final updatedBlock = await useCase('s1', TaskStatus.completed);

      expect(updatedBlock.sessions.length, 1);
      expect(updatedBlock.sessions.first.status, TaskStatus.completed);
    });

    test('should mark session as failed', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final block = DeepWorkBlockEntity(
        id: 'block-1',
        date: todayStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [
          DeepWorkSession(id: 's1', title: 'Session 1', status: TaskStatus.pending),
        ],
      );
      mockRepository.addBlockDirect(block);

      final updatedBlock = await useCase('s1', TaskStatus.failed);

      expect(updatedBlock.sessions.first.status, TaskStatus.failed);
    });

    test('should throw when session not found', () async {
      expect(() => useCase('non-existent', TaskStatus.completed), throwsStateError);
    });
  });
}