// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deep_work_session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeepWorkSessionModelAdapter extends TypeAdapter<DeepWorkSessionModel> {
  @override
  final int typeId = 2;

  @override
  DeepWorkSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DeepWorkSessionModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      status: fields[3] as TaskStatus,
    );
  }

  @override
  void write(BinaryWriter writer, DeepWorkSessionModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeepWorkSessionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
