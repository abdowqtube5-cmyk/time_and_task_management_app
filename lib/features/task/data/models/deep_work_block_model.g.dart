// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deep_work_block_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeepWorkBlockModelAdapter extends TypeAdapter<DeepWorkBlockModel> {
  @override
  final int typeId = 3;

  @override
  DeepWorkBlockModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DeepWorkBlockModel(
      id: fields[0] as String,
      date: fields[1] as String,
      period: fields[2] as BlockPeriod,
      startTime: fields[3] as String,
      endTime: fields[4] as String,
      sessions: (fields[5] as List).cast<DeepWorkSessionModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, DeepWorkBlockModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.period)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.sessions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeepWorkBlockModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
