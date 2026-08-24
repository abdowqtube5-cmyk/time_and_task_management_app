// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_draft_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WeeklyDraftModelAdapter extends TypeAdapter<WeeklyDraftModel> {
  @override
  final int typeId = 1;

  @override
  WeeklyDraftModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WeeklyDraftModel(
      id: fields[0] as String,
      title: fields[1] as String,
      targetDate: fields[2] as String,
      createdAt: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WeeklyDraftModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.targetDate)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyDraftModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
