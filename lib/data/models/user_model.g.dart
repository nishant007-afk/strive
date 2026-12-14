// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 3;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      name: fields[0] as String,
      age: fields[1] as int,
      occupation: fields[2] as String,
      goals: (fields[3] as List?)?.cast<String>(),
      wakeUpTime: fields[4] as String,
      sleepTime: fields[5] as String,
      struggles: (fields[6] as List?)?.cast<String>(),
      longTermGoals: (fields[7] as List?)?.cast<String>(),
      currentHabits: (fields[8] as List?)?.cast<String>(),
      focusAreas: (fields[9] as List?)?.cast<String>(),
      level: fields[10] as int,
      totalXp: fields[11] as int,
      currentXp: fields[12] as int,
      coins: fields[13] as int,
      diamonds: fields[14] as int,
      currentStreak: fields[15] as int,
      longestStreak: fields[16] as int,
      badges: (fields[17] as List?)?.cast<String>(),
      achievements: (fields[18] as List?)?.cast<String>(),
      avatarPath: fields[19] as String?,
      theme: fields[20] as String,
      createdAt: fields[21] as DateTime?,
      lastLoginDate: fields[22] as DateTime?,
      totalTasksCompleted: fields[23] as int,
      totalHabitsCompleted: fields[24] as int,
      averageProductivity: fields[26] as double,
      title: fields[27] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(27)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.age)
      ..writeByte(2)
      ..write(obj.occupation)
      ..writeByte(3)
      ..write(obj.goals)
      ..writeByte(4)
      ..write(obj.wakeUpTime)
      ..writeByte(5)
      ..write(obj.sleepTime)
      ..writeByte(6)
      ..write(obj.struggles)
      ..writeByte(7)
      ..write(obj.longTermGoals)
      ..writeByte(8)
      ..write(obj.currentHabits)
      ..writeByte(9)
      ..write(obj.focusAreas)
      ..writeByte(10)
      ..write(obj.level)
      ..writeByte(11)
      ..write(obj.totalXp)
      ..writeByte(12)
      ..write(obj.currentXp)
      ..writeByte(13)
      ..write(obj.coins)
      ..writeByte(14)
      ..write(obj.diamonds)
      ..writeByte(15)
      ..write(obj.currentStreak)
      ..writeByte(16)
      ..write(obj.longestStreak)
      ..writeByte(17)
      ..write(obj.badges)
      ..writeByte(18)
      ..write(obj.achievements)
      ..writeByte(19)
      ..write(obj.avatarPath)
      ..writeByte(20)
      ..write(obj.theme)
      ..writeByte(21)
      ..write(obj.createdAt)
      ..writeByte(22)
      ..write(obj.lastLoginDate)
      ..writeByte(23)
      ..write(obj.totalTasksCompleted)
      ..writeByte(24)
      ..write(obj.totalHabitsCompleted)
      ..writeByte(26)
      ..write(obj.averageProductivity)
      ..writeByte(27)
      ..write(obj.title);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
