import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/complete_task_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('CompleteTaskUseCase', () {
    late MockTaskRepository mockRepository;
    late CompleteTaskUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = CompleteTaskUseCase(mockRepository);
    });

    test('should mark task as completed', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));

      final task = await useCase('1', TaskStatus.completed);

      expect(task.id, '1');
      expect(task.status, TaskStatus.completed);
    });

    test('should mark task as failed', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));

      final task = await useCase('1', TaskStatus.failed);

      expect(task.id, '1');
      expect(task.status, TaskStatus.failed);
    });

    test('should throw when task not found', () async {
      expect(() => useCase('non-existent', TaskStatus.completed), throwsStateError);
    });
  });
}