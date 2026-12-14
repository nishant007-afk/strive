// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      priority: fields[3] as String,
      category: fields[4] as String,
      difficulty: fields[5] as String,
      estimatedMinutes: fields[6] as int,
      deadline: fields[7] as DateTime?,
      isRecurring: fields[8] as bool,
      recurrencePattern: fields[9] as String,
      reminderTime: fields[10] as DateTime?,
      subtasks: (fields[11] as List?)?.cast<String>(),
      labels: (fields[12] as List?)?.cast<String>(),
      state: fields[13] as String,
      progress: fields[14] as double,
      createdAt: fields[15] as DateTime?,
      completedAt: fields[16] as DateTime?,
      updatedAt: fields[17] as DateTime?,
      colorTag: fields[18] as String?,
      xpReward: fields[19] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.priority)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.difficulty)
      ..writeByte(6)
      ..write(obj.estimatedMinutes)
      ..writeByte(7)
      ..write(obj.deadline)
      ..writeByte(8)
      ..write(obj.isRecurring)
      ..writeByte(9)
      ..write(obj.recurrencePattern)
      ..writeByte(10)
      ..write(obj.reminderTime)
      ..writeByte(11)
      ..write(obj.subtasks)
      ..writeByte(12)
      ..write(obj.labels)
      ..writeByte(13)
      ..write(obj.state)
      ..writeByte(14)
      ..write(obj.progress)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.completedAt)
      ..writeByte(17)
      ..write(obj.updatedAt)
      ..writeByte(18)
      ..write(obj.colorTag)
      ..writeByte(19)
      ..write(obj.xpReward);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
