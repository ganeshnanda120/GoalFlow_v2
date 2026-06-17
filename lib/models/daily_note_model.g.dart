// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_note_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyNoteModelAdapter extends TypeAdapter<DailyNoteModel> {
  @override
  final int typeId = 4;

  @override
  DailyNoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyNoteModel(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      content: fields[2] as String,
      mood: fields[3] as String?,
      gratitudeItems: (fields[4] as List?)?.cast<String>(),
      goals: (fields[5] as List?)?.cast<String>(),
      energyLevel: fields[6] as int?,
      notes: fields[7] as String?,
      createdAt: fields[8] as DateTime,
      updatedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyNoteModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.mood)
      ..writeByte(4)
      ..write(obj.gratitudeItems)
      ..writeByte(5)
      ..write(obj.goals)
      ..writeByte(6)
      ..write(obj.energyLevel)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyNoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
