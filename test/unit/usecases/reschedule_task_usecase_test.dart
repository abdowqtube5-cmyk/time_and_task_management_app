import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/reschedule_task_usecase.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_entity.dart';
import 'package:time_and_task_management_app/features/task/domain/entities/task_status.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('RescheduleTaskUseCase', () {
    late MockTaskRepository mockRepository;
    late RescheduleTaskUseCase useCase;

    setUp(() {
      mockRepository = MockTaskRepository();
      useCase = RescheduleTaskUseCase(mockRepository);
    });

    test('should reschedule task to a new date', () async {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final tomorrow = today.add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      mockRepository.addTaskDirect(TaskEntity(
        id: '1',
        title: 'Test Task',
        date: todayStr,
        time: '09:00',
        status: TaskStatus.pending,
      ));

      final task = await useCase('1', tomorrowStr);

      expect(task.id, '1');
      expect(task.date, tomorrowStr);
      expect(task.time, '09:00'); // Time unchanged
      expect(task.title, 'Test Task'); // Title unchanged
    });

    test('should throw when task not found', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      expect(() => useCase('non-existent', tomorrowStr), throwsStateError);
    });
  });
}