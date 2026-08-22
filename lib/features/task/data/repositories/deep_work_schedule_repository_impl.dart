// DeepWorkScheduleRepositoryImpl - Repository Implementation (Constitution Principle VII)

import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/deep_work_session.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/deep_work_schedule_repository.dart';
import '../datasources/hive_deep_work_block_datasource.dart';

/// Implementation of DeepWorkScheduleRepository using Hive data source
class DeepWorkScheduleRepositoryImpl implements DeepWorkScheduleRepository {
  final HiveDeepWorkBlockDataSource _dataSource;

  DeepWorkScheduleRepositoryImpl(this._dataSource);

  @override
  Future<List<DeepWorkBlockEntity>> getBlocksForDate(String date) {
    return _dataSource.getBlocksForDate(date);
  }

  @override
  Future<DeepWorkBlockEntity> addSession(String blockId, DeepWorkSession session) {
    return _dataSource.addSession(blockId, session);
  }

  @override
  Future<DeepWorkBlockEntity> completeSession(String sessionId, TaskStatus status) {
    return _dataSource.completeSession(sessionId, status);
  }

  @override
  Future<void> deleteSession(String sessionId) {
    return _dataSource.deleteSession(sessionId);
  }
}