import 'package:hive/hive.dart';

import '../../domain/entities/weekly_draft_entity.dart';

part 'weekly_draft_model.g.dart';

/// Hive-bound persistence model for [WeeklyDraftEntity].
///
/// Lightweight scheduled draft: only [id], [title], [targetDate], [createdAt].
/// No [time]/[status] until promotion (FR-017). typeId 1.
@HiveType(typeId: 1)
class WeeklyDraftModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String targetDate; // YYYY-MM-DD

  @HiveField(3)
  String createdAt; // ISO-8601

  WeeklyDraftModel({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.createdAt,
  });

  WeeklyDraftEntity toEntity() => WeeklyDraftEntity(
        id: id,
        title: title,
        targetDate: targetDate,
        createdAt: createdAt,
      );

  factory WeeklyDraftModel.fromEntity(WeeklyDraftEntity entity) => WeeklyDraftModel(
        id: entity.id,
        title: entity.title,
        targetDate: entity.targetDate,
        createdAt: entity.createdAt,
      );
}
