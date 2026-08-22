import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_deep_work_blocks_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('GetDeepWorkBlocksUseCase', () {
    late MockDeepWorkScheduleRepository mockRepository;
    late GetDeepWorkBlocksUseCase useCase;

    setUp(() {
      mockRepository = MockDeepWorkScheduleRepository();
      useCase = GetDeepWorkBlocksUseCase(mockRepository);
    });

    test('should return blocks for the given date', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final tomorrow = today.add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      final morningBlock = DeepWorkBlockEntity(
        id: 'block-1',
        date: todayStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [
          DeepWorkSession(id: 's1', title: 'Session 1', status: TaskStatus.pending),
        ],
      );
      final eveningBlock = DeepWorkBlockEntity(
        id: 'block-2',
        date: todayStr,
        period: BlockPeriod.evening,
        startTime: '20:00',
        endTime: '23:00',
        sessions: [],
      );
      final tomorrowBlock = DeepWorkBlockEntity(
        id: 'block-3',
        date: tomorrowStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [],
      );

      mockRepository.addBlockDirect(morningBlock);
      mockRepository.addBlockDirect(eveningBlock);
      mockRepository.addBlockDirect(tomorrowBlock);

      final blocks = await useCase(todayStr);

      expect(blocks.length, 2);
      expect(blocks.any((b) => b.period == BlockPeriod.morning), true);
      expect(blocks.any((b) => b.period == BlockPeriod.evening), true);
    });

    test('should return empty list when no blocks for date', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final blocks = await useCase(todayStr);

      expect(blocks, isEmpty);
    });
  });
}