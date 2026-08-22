// Hive Type Adapters for Enums (Constitution Principle VII)

import 'package:hive/hive.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/entities/block_period.dart';

/// Type adapter for TaskStatus enum
class TaskStatusAdapter extends TypeAdapter<TaskStatus> {
  @override
  final int typeId = 10;

  @override
  TaskStatus read(BinaryReader reader) {
    final index = reader.readByte();
    return TaskStatus.values[index];
  }

  @override
  void write(BinaryWriter writer, TaskStatus obj) {
    writer.writeByte(obj.index);
  }
}

/// Type adapter for BlockPeriod enum
class BlockPeriodAdapter extends TypeAdapter<BlockPeriod> {
  @override
  final int typeId = 11;

  @override
  BlockPeriod read(BinaryReader reader) {
    final index = reader.readByte();
    return BlockPeriod.values[index];
  }

  @override
  void write(BinaryWriter writer, BlockPeriod obj) {
    writer.writeByte(obj.index);
  }
}