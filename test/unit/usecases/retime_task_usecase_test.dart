import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/retime_task_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('RetimeTaskUseCase', () {
    late MockTaskRepository mockRepository;
    late RetimeTaskUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = RetimeTaskUseCase(mockRepository);
    });

    test('should update only the time of a task', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));

      final task = await useCase('1', '14:30');

      expect(task.id, '1');
      expect(task.time, '14:30');
      expect(task.date, todayStr); // Date unchanged
      expect(task.title, 'Test Task'); // Title unchanged
    });

    test('should throw when task not found', () async {
      expect(() => useCase('non-existent', '14:30'), throwsStateError);
    });
  });
}