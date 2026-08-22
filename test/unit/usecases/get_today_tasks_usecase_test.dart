import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/get_today_tasks_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('GetTodayTasksUseCase', () {
    late MockTaskRepository mockRepository;
    late GetTodayTasksUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = GetTodayTasksUseCase(mockRepository);
    });

    test('should return only today\'s tasks', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final yesterday = today.subtract(const Duration(days: 1));
      final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Today Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));
      mockRepository.addTaskDirect(TaskEntity(
        id: '2',
        title: 'Yesterday Task',
        date: yesterdayStr,
        time: '10:00',
        status: TaskStatus.pending,
      ));

      final tasks = await useCase();

      expect(tasks.length, 1);
      expect(tasks.first.id, '1');
      expect(tasks.first.title, 'Today Task');
    });

    test('should return empty list when no tasks for today', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Yesterday Task',
        date: yesterdayStr,
        time: '10:00',
        status: TaskStatus.pending,
      ));

      final tasks = await useCase();

      expect(tasks, isEmpty);
    });
  });
}