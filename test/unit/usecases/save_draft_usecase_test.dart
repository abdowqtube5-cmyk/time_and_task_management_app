import 'package:flutter_test/flutter_test.dart';
import 'package:time_and_task_management_app/features/task/domain/usecases/save_draft_usecase.dart';
import '../mocks/mock_repositories.dart';

void main() {
  group('SaveDraftUseCase', () {
    late MockWeeklyDraftRepository mockRepository;
    late SaveDraftUseCase useCase;

    setUp(() {
      mockRepository = MockWeeklyDraftRepository();
      useCase = SaveDraftUseCase(mockRepository);
    });

    test('should save a draft for a future date', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      final draft = await useCase(
        title: 'Future Task',
        targetDate: tomorrowStr,
      );

      expect(draft.title, 'Future Task');
      expect(draft.targetDate, tomorrowStr);
      expect(draft.createdAt, isNotEmpty);
      expect(draft.id, isNotEmpty);
    });

    test('should persist draft in repository', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      final draft = await useCase(
        title: 'Future Task',
        targetDate: tomorrowStr,
      );

      final drafts = await mockRepository.getDraftsForDate(tomorrowStr);
      expect(drafts.length, 1);
      expect(drafts.first.id, draft.id);
    });
  });
}