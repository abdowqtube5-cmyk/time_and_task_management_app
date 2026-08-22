import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_weekly_items_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('GetWeeklyItemsUseCase', () {
    late MockTaskRepository mockTaskRepository;
    late MockWeeklyDraftRepository mockDraftRepository;
    late MockDeepWorkScheduleRepository mockDeepWorkRepository;
    late GetWeeklyItemsUseCase useCase;

    setUp(() {
      mockTaskRepository = MockTaskRepository();
      mockDraftRepository = MockWeeklyDraftRepository();
      mockDeepWorkRepository = MockDeepWorkScheduleRepository();
      useCase = GetWeeklyItemsUseCase(
        mockTaskRepository,
        mockDraftRepository,
        mockDeepWorkRepository,
      );
    });

    test('should return combined items from all repositories', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final tomorrow = today.add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      mockTaskRepository.addTaskDirect(TaskEntity(
        id: 'task-1',
        title: 'Future Task',
        date: tomorrowStr,
        time: '10:00',
        status: TaskStatus.pending,
      ));
      mockDraftRepository.addDraftDirect(WeeklyDraftEntity(
        id: 'draft-1',
        title: 'Draft Task',
        targetDate: tomorrowStr,
        createdAt: DateTime.now().toIso8601String(),
      ));
      mockDeepWorkRepository.addBlockDirect(DeepWorkBlockEntity(
        id: 'block-1',
        date: todayStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [
          DeepWorkSession(id: 's1', title: 'Session', status: TaskStatus.pending),
        ],
      ));

      final items = await useCase();

      expect(items.length, 3);
      expect(items.any((i) => i is TaskEntity && i.id == 'task-1'), true);
      expect(items.any((i) => i is WeeklyDraftEntity && i.id == 'draft-1'), true);
      expect(items.any((i) => i is DeepWorkBlockEntity && i.id == 'block-1'), true);
    });
  });
}