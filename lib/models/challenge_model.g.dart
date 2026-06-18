// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChallengeModelAdapter extends TypeAdapter<ChallengeModel> {
  @override
  final int typeId = 5;

  @override
  ChallengeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChallengeModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      category: fields[3] as String?,
      startDate: fields[4] as DateTime,
      endDate: fields[5] as DateTime?,
      durationDays: fields[6] as int,
      completedDays: fields[7] as int,
      currentStreak: fields[8] as int,
      longestStreak: fields[9] as int,
      isCompleted: fields[10] as bool,
      completionDates: (fields[11] as List?)?.cast<DateTime>(),
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
      status: fields[14] as String,
      dayStatuses: (fields[15] as List).cast<String>(),
      lastCheckInDate: fields[16] as DateTime?,
      dayExperiences: (fields[17] as Map?)?.cast<String, String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ChallengeModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.endDate)
      ..writeByte(6)
      ..write(obj.durationDays)
      ..writeByte(7)
      ..write(obj.completedDays)
      ..writeByte(8)
      ..write(obj.currentStreak)
      ..writeByte(9)
      ..write(obj.longestStreak)
      ..writeByte(10)
      ..write(obj.isCompleted)
      ..writeByte(11)
      ..write(obj.completionDates)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.status)
      ..writeByte(15)
      ..write(obj.dayStatuses)
      ..writeByte(16)
      ..write(obj.lastCheckInDate)
      ..writeByte(17)
      ..write(obj.dayExperiences);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChallengeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
