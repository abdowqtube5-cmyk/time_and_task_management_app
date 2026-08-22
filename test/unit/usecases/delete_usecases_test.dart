import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/delete_task_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/delete_draft_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/delete_deep_work_session_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/weekly_draft_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_block_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/deep_work_session.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/block_period.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('DeleteTaskUseCase', () {
    late MockTaskRepository mockRepository;
    late DeleteTaskUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = DeleteTaskUseCase(mockRepository);
    });

    test('should delete a task', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));

      await useCase('1');

      final tasks = await mockRepository.getTasksByDate(todayStr);
      expect(tasks, isEmpty);
    });
  });

  group('DeleteDraftUseCase', () {
    late MockWeeklyDraftRepository mockRepository;
    late DeleteDraftUseCase useCase;

    setUp(() {
      mockRepository = MockWeeklyDraftRepository();
      useCase = DeleteDraftUseCase(mockRepository);
    });

    test('should delete a draft', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      mockRepository.addDraftDirect(WeeklyDraftEntity(
        id: '1',
        title: 'Draft Task',
        targetDate: tomorrowStr,
        createdAt: DateTime.now().toIso8601String(),
      ));

      await useCase('1');

      final drafts = await mockRepository.getDraftsForDate(tomorrowStr);
      expect(drafts, isEmpty);
    });
  });

  group('DeleteDeepWorkSessionUseCase', () {
    late MockDeepWorkScheduleRepository mockRepository;
    late DeleteDeepWorkSessionUseCase useCase;

    setUp(() {
      mockRepository = MockDeepWorkScheduleRepository();
      useCase = DeleteDeepWorkSessionUseCase(mockRepository);
    });

    test('should delete a session from a block', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      mockRepository.addBlockDirect(DeepWorkBlockEntity(
        id: 'block-1',
        date: todayStr,
        period: BlockPeriod.morning,
        startTime: '08:00',
        endTime: '12:00',
        sessions: [
          DeepWorkSession(id: 's1', title: 'Session 1', status: TaskStatus.pending),
          DeepWorkSession(id: 's2', title: 'Session 2', status: TaskStatus.pending),
        ],
      ));

      await useCase('s1');

      final blocks = await mockRepository.getBlocksForDate(todayStr);
      expect(blocks.length, 1);
      expect(blocks.first.sessions.length, 1);
      expect(blocks.first.sessions.first.id, 's2');
    });
  });
}