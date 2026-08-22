// HiveDeepWorkBlockDataSource - Data Source (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/deep_work_session.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/block_period.dart';
import '../models/deep_work_block_model.dart';
import '../models/deep_work_session_model.dart';
import '../models/adapters.dart';

/// Hive data source for deep-work blocks.
/// Applies daily-isolation filter (date == today) internally per Principle VII.
class HiveDeepWorkBlockDataSource {
  static const String _boxName = 'deep_work_blocks';

  late Box<DeepWorkBlockModel> _box;

  /// Initializes the data source
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(BlockPeriodAdapter().typeId)) {
      Hive.registerAdapter(BlockPeriodAdapter());
    }
    if (!Hive.isAdapterRegistered(TaskStatusAdapter().typeId)) {
      Hive.registerAdapter(TaskStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DeepWorkSessionModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(DeepWorkBlockModelAdapter());
    }
    _box = await Hive.openBox<DeepWorkBlockModel>(_boxName);
  }

  /// Generates the block key
  String _blockKey(String date, BlockPeriod period) => '${date}_${period.value}';

  /// Gets all blocks for today (applies date == today filter)
  Future<List<DeepWorkBlockEntity>> getBlocksForDate(String date) async {
    return _box.values
        .where((model) => model.date == date)
        .map((model) => model.toEntity())
        .toList();
  }

  /// Adds a session to a block
  Future<DeepWorkBlockEntity> addSession(String blockId, DeepWorkSession session) async {
    final model = _box.get(blockId);
    if (model == null) throw StateError('Block not found: $blockId');

    final sessionModel = DeepWorkSessionModel.fromEntity(session);
    final updatedSessions = [...model.sessions, sessionModel];
    final updated = DeepWorkBlockModel(
      id: model.id,
      date: model.date,
      period: model.period,
      startTime: model.startTime,
      endTime: model.endTime,
      sessions: updatedSessions,
    );
    await _box.put(blockId, updated);
    return updated.toEntity();
  }

  /// Completes or fails a session
  Future<DeepWorkBlockEntity> completeSession(String sessionId, TaskStatus status) async {
    // Find the block containing this session
    DeepWorkBlockModel? parentModel;
    for (final model in _box.values) {
      if (model.sessions.any((s) => s.id == sessionId)) {
        parentModel = model;
        break;
      }
    }
    if (parentModel == null) throw StateError('Session not found: $sessionId');

    final updatedSessions = parentModel.sessions.map((s) {
      if (s.id == sessionId) {
        return DeepWorkSessionModel(
          id: s.id,
          title: s.title,
          description: s.description,
          status: status,
        );
      }
      return s;
    }).toList();

    final updated = DeepWorkBlockModel(
      id: parentModel.id,
      date: parentModel.date,
      period: parentModel.period,
      startTime: parentModel.startTime,
      endTime: parentModel.endTime,
      sessions: updatedSessions,
    );
    await _box.put(parentModel.id, updated);
    return updated.toEntity();
  }

  /// Deletes a session
  Future<void> deleteSession(String sessionId) async {
    // Find the block containing this session
    DeepWorkBlockModel? parentModel;
    for (final model in _box.values) {
      if (model.sessions.any((s) => s.id == sessionId)) {
        parentModel = model;
        break;
      }
    }
    if (parentModel == null) throw StateError('Session not found: $sessionId');

    final updatedSessions = parentModel.sessions.where((s) => s.id != sessionId).toList();
    final updated = DeepWorkBlockModel(
      id: parentModel.id,
      date: parentModel.date,
      period: parentModel.period,
      startTime: parentModel.startTime,
      endTime: parentModel.endTime,
      sessions: updatedSessions,
    );
    await _box.put(parentModel.id, updated);
  }

  /// Gets a block by date and period
  Future<DeepWorkBlockEntity?> getBlock(String date, BlockPeriod period) async {
    final key = _blockKey(date, period);
    final model = _box.get(key);
    return model?.toEntity();
  }

  /// Gets all blocks (for Weekly view)
  Future<List<DeepWorkBlockEntity>> getAllBlocks() async {
    return _box.values.map((model) => model.toEntity()).toList();
  }

  /// Closes the box
  Future<void> close() async {
    await _box.close();
  }
}