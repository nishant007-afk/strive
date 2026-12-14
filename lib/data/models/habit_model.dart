import 'package:hive/hive.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 1)
class HabitModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String icon;

  @HiveField(3)
  String color;

  @HiveField(4)
  String category;

  @HiveField(5)
  String frequency; // Daily, Weekly, Monthly

  @HiveField(6)
  String difficulty; // Easy, Medium, Hard

  @HiveField(7)
  int xpReward;

  @HiveField(8)
  int failurePenalty;

  @HiveField(9)
  int currentStreak;

  @HiveField(10)
  int longestStreak;

  @HiveField(11)
  List<DateTime> completionHistory;

  @HiveField(12)
  List<String> reminderTimes; // "HH:mm" format

  @HiveField(13)
  DateTime createdAt;

  @HiveField(14)
  bool isActive;

  @HiveField(15)
  int totalCompletions;

  @HiveField(16)
  int targetPerDay;

  @HiveField(17)
  int todayCount;

  HabitModel({
    required this.id,
    required this.name,
    this.icon = '',
    this.color = '#5B5CFF',
    this.category = 'Custom',
    this.frequency = 'Daily',
    this.difficulty = 'Medium',
    this.xpReward = 20,
    this.failurePenalty = 5,
    this.currentStreak = 0,
    this.longestStreak = 0,
    List<DateTime>? completionHistory,
    List<String>? reminderTimes,
    DateTime? createdAt,
    this.isActive = true,
    this.totalCompletions = 0,
    this.targetPerDay = 1,
    this.todayCount = 0,
  })  : completionHistory = completionHistory ?? [],
        reminderTimes = reminderTimes ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get consistencyRate {
    if (completionHistory.isEmpty || totalCompletions == 0) return 0.0;
    final daysSinceCreation =
        DateTime.now().difference(createdAt).inDays + 1;
    return (totalCompletions / daysSinceCreation).clamp(0.0, 1.0);
  }

  bool get isCompletedToday {
    final today = DateTime.now();
    return completionHistory.any((date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day);
  }

  HabitModel copyWith({
    String? name,
    String? icon,
    String? color,
    String? category,
    String? frequency,
    String? difficulty,
    int? xpReward,
    int? failurePenalty,
    int? currentStreak,
    int? longestStreak,
    List<DateTime>? completionHistory,
    List<String>? reminderTimes,
    bool? isActive,
    int? totalCompletions,
    int? targetPerDay,
    int? todayCount,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      difficulty: difficulty ?? this.difficulty,
      xpReward: xpReward ?? this.xpReward,
      failurePenalty: failurePenalty ?? this.failurePenalty,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      completionHistory:
          completionHistory ?? List.from(this.completionHistory),
      reminderTimes: reminderTimes ?? List.from(this.reminderTimes),
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      targetPerDay: targetPerDay ?? this.targetPerDay,
      todayCount: todayCount ?? this.todayCount,
    );
  }
}
