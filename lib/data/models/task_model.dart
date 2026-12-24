import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String priority; // Low, Medium, High

  @HiveField(4)
  String category;

  @HiveField(5)
  String difficulty; // Easy, Medium, Hard, Expert

  @HiveField(6)
  int estimatedMinutes;

  @HiveField(7)
  DateTime? deadline;

  @HiveField(8)
  bool isRecurring;

  @HiveField(9)
  String recurrencePattern; // daily, weekly, monthly

  @HiveField(10)
  DateTime? reminderTime;

  @HiveField(11)
  List<String> subtasks;

  @HiveField(12)
  List<String> labels;

  @HiveField(13)
  String
      state; // Not Started, In Progress, Completed, Skipped, Missed, Archived

  @HiveField(14)
  double progress; // 0.0 to 1.0

  @HiveField(15)
  DateTime createdAt;

  @HiveField(16)
  DateTime? completedAt;

  @HiveField(17)
  DateTime updatedAt;

  @HiveField(18)
  String? colorTag;

  @HiveField(19)
  int xpReward;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = 'Medium',
    this.category = 'Custom',
    this.difficulty = 'Medium',
    this.estimatedMinutes = 30,
    this.deadline,
    this.isRecurring = false,
    this.recurrencePattern = 'daily',
    this.reminderTime,
    List<String>? subtasks,
    List<String>? labels,
    this.state = 'Not Started',
    this.progress = 0.0,
    DateTime? createdAt,
    this.completedAt,
    DateTime? updatedAt,
    this.colorTag,
    this.xpReward = 20,
  })  : subtasks = subtasks ?? [],
        labels = labels ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isCompleted => state == 'Completed';
  bool get isOverdue =>
      deadline != null && deadline!.isBefore(DateTime.now()) && !isCompleted;

  int get xpForTask {
    switch (difficulty) {
      case 'Easy':
        return 10;
      case 'Medium':
        return 20;
      case 'Hard':
        return 40;
      case 'Expert':
        return 60;
      default:
        return 20;
    }
  }

  TaskModel copyWith({
    String? title,
    String? description,
    String? priority,
    String? category,
    String? difficulty,
    int? estimatedMinutes,
    DateTime? deadline,
    bool? isRecurring,
    String? recurrencePattern,
    DateTime? reminderTime,
    List<String>? subtasks,
    List<String>? labels,
    String? state,
    double? progress,
    DateTime? completedAt,
    String? colorTag,
    int? xpReward,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      deadline: deadline ?? this.deadline,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrencePattern: recurrencePattern ?? this.recurrencePattern,
      reminderTime: reminderTime ?? this.reminderTime,
      subtasks: subtasks ?? List.from(this.subtasks),
      labels: labels ?? List.from(this.labels),
      state: state ?? this.state,
      progress: progress ?? this.progress,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: DateTime.now(),
      colorTag: colorTag ?? this.colorTag,
      xpReward: xpReward ?? this.xpReward,
    );
  }
}
