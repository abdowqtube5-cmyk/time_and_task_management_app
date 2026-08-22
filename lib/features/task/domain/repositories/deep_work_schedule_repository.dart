// DeepWorkScheduleRepository - Domain Repository Interface (Pure Dart, Constitution Principle II)

import '../entities/deep_work_block_entity.dart';
import '../entities/deep_work_session.dart';
import '../entities/task_status.dart';

/// Abstract contract for deep-work schedule persistence and retrieval.
/// Implementation lives in the Data layer.
abstract class DeepWorkScheduleRepository {
  /// Gets all deep-work blocks for a specific date (applies date == today filter)
  Future<List<DeepWorkBlockEntity>> getBlocksForDate(String date);

  /// Adds a session to a deep-work block (FR-005)
  Future<DeepWorkBlockEntity> addSession(String blockId, DeepWorkSession session);

  /// Completes or fails a deep-work session (FR-007)
  Future<DeepWorkBlockEntity> completeSession(String sessionId, TaskStatus status);

  /// Deletes a deep-work session (weekly-only, FR-015/16)
  Future<void> deleteSession(String sessionId);
}