// GetWeeklyItemsUseCase - Domain Use Case (Pure Dart, Constitution Principle II)

import '../repositories/task_repository.dart';
import '../repositories/weekly_draft_repository.dart';
import '../repositories/deep_work_schedule_repository.dart';

/// Use case for getting all weekly items (drafts + future tasks + future deep-work blocks)
class GetWeeklyItemsUseCase {
  final TaskRepository _taskRepository;
  final WeeklyDraftRepository _draftRepository;
  final DeepWorkScheduleRepository _deepWorkRepository;

  GetWeeklyItemsUseCase(
    this._taskRepository,
    this._draftRepository,
    this._deepWorkRepository,
  );

  Future<List<dynamic>> call() async {
    final today = _today();
    
    // Get future tasks (date >= today)
    final futureTasks = await _taskRepository.getFutureTasks();
    
    // Get all drafts
    final drafts = await _draftRepository.getWeeklyItems();
    
    // Get all deep-work blocks
    final blocks = await _deepWorkRepository.getBlocksForDate(today);
    
    // Combine and sort by date
    final allItems = <dynamic>[];
    allItems.addAll(futureTasks);
    allItems.addAll(drafts);
    allItems.addAll(blocks);
    
    return allItems;
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}