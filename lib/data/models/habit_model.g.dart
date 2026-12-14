// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 1;

  @override
  HabitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitModel(
      id: fields[0] as String,
      name: fields[1] as String,
      icon: fields[2] as String,
      color: fields[3] as String,
      category: fields[4] as String,
      frequency: fields[5] as String,
      difficulty: fields[6] as String,
      xpReward: fields[7] as int,
      failurePenalty: fields[8] as int,
      currentStreak: fields[9] as int,
      longestStreak: fields[10] as int,
      completionHistory: (fields[11] as List?)?.cast<DateTime>(),
      reminderTimes: (fields[12] as List?)?.cast<String>(),
      createdAt: fields[13] as DateTime?,
      isActive: fields[14] as bool,
      totalCompletions: fields[15] as int,
      targetPerDay: fields[16] as int,
      todayCount: fields[17] as int,
    );
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.icon)
      ..writeByte(3)
      ..write(obj.color)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.frequency)
      ..writeByte(6)
      ..write(obj.difficulty)
      ..writeByte(7)
      ..write(obj.xpReward)
      ..writeByte(8)
      ..write(obj.failurePenalty)
      ..writeByte(9)
      ..write(obj.currentStreak)
      ..writeByte(10)
      ..write(obj.longestStreak)
      ..writeByte(11)
      ..write(obj.completionHistory)
      ..writeByte(12)
      ..write(obj.reminderTimes)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.isActive)
      ..writeByte(15)
      ..write(obj.totalCompletions)
      ..writeByte(16)
      ..write(obj.targetPerDay)
      ..writeByte(17)
      ..write(obj.todayCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
