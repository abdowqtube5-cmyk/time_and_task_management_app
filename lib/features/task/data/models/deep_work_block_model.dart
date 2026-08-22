// DeepWorkBlockModel - Hive Model (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/deep_work_block_entity.dart';
import '../../domain/entities/block_period.dart';
import 'deep_work_session_model.dart';

part 'deep_work_block_model.g.dart';

/// Hive-bound model for DeepWorkBlockEntity
@HiveType(typeId: 3)
class DeepWorkBlockModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String date;

  @HiveField(2)
  final BlockPeriod period;

  @HiveField(3)
  final String startTime;

  @HiveField(4)
  final String endTime;

  @HiveField(5)
  final List<DeepWorkSessionModel> sessions;

  DeepWorkBlockModel({
    required this.id,
    required this.date,
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.sessions,
  });

  /// Creates a DeepWorkBlockModel from a DeepWorkBlockEntity
  factory DeepWorkBlockModel.fromEntity(DeepWorkBlockEntity entity) {
    return DeepWorkBlockModel(
      id: entity.id,
      date: entity.date,
      period: entity.period,
      startTime: entity.startTime,
      endTime: entity.endTime,
      sessions: entity.sessions.map(DeepWorkSessionModel.fromEntity).toList(),
    );
  }

  /// Converts to a DeepWorkBlockEntity
  DeepWorkBlockEntity toEntity() {
    return DeepWorkBlockEntity(
      id: id,
      date: date,
      period: period,
      startTime: startTime,
      endTime: endTime,
      sessions: sessions.map((m) => m.toEntity()).toList(),
    );
  }
}