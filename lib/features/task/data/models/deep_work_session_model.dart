// DeepWorkSessionModel - Hive Model (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/deep_work_session.dart';
import '../../domain/entities/task_status.dart';

part 'deep_work_session_model.g.dart';

/// Hive-bound model for DeepWorkSession
@HiveType(typeId: 2)
class DeepWorkSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final TaskStatus status;

  DeepWorkSessionModel({
    required this.id,
    required this.title,
    this.description,
    required this.status,
  });

  /// Creates a DeepWorkSessionModel from a DeepWorkSession
  factory DeepWorkSessionModel.fromEntity(DeepWorkSession entity) {
    return DeepWorkSessionModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status,
    );
  }

  /// Converts to a DeepWorkSession
  DeepWorkSession toEntity() {
    return DeepWorkSession(
      id: id,
      title: title,
      description: description,
      status: status,
    );
  }
}