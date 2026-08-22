import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/add_task_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('AddTaskUseCase', () {
    late MockTaskRepository mockRepository;
    late AddTaskUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = AddTaskUseCase(mockRepository);
    });

    test('should add a task for today', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final task = await useCase(
        title: 'Test Task',
        description: 'Test Description',
        date: todayStr,
        time: '09:00',
      );

      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.date, todayStr);
      expect(task.time, '09:00');
      expect(task.status, TaskStatus.pending);
      expect(task.id, isNotEmpty);
    });

    test('should add a task with default pending status', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final task = await useCase(
        title: 'Test Task',
        date: todayStr,
        time: '10:00',
      );

      expect(task.status, TaskStatus.pending);
    });

    test('should persist task in repository', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final task = await useCase(
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
      );

      final stored = await mockRepository.getTask(task.id);
      expect(stored, isNotNull);
      expect(stored!.title, 'Test Task');
    });
  });
}