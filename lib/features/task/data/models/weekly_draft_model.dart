// WeeklyDraftModel - Hive Model (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/weekly_draft_entity.dart';

part 'weekly_draft_model.g.dart';

/// Hive-bound model for WeeklyDraftEntity
@HiveType(typeId: 1)
class WeeklyDraftModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String targetDate;

  @HiveField(3)
  final String createdAt;

  WeeklyDraftModel({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.createdAt,
  });

  /// Creates a WeeklyDraftModel from a WeeklyDraftEntity
  factory WeeklyDraftModel.fromEntity(WeeklyDraftEntity entity) {
    return WeeklyDraftModel(
      id: entity.id,
      title: entity.title,
      targetDate: entity.targetDate,
      createdAt: entity.createdAt,
    );
  }

  /// Converts to a WeeklyDraftEntity
  WeeklyDraftEntity toEntity() {
    return WeeklyDraftEntity(
      id: id,
      title: title,
      targetDate: targetDate,
      createdAt: createdAt,
    );
  }
}