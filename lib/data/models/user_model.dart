import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 3)
class UserModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  String occupation;

  @HiveField(3)
  List<String> goals;

  @HiveField(4)
  String wakeUpTime;

  @HiveField(5)
  String sleepTime;

  @HiveField(6)
  List<String> struggles;

  @HiveField(7)
  List<String> longTermGoals;

  @HiveField(8)
  List<String> currentHabits;

  @HiveField(9)
  List<String> focusAreas;

  @HiveField(10)
  int level;

  @HiveField(11)
  int totalXp;

  @HiveField(12)
  int currentXp;

  @HiveField(13)
  int coins;

  @HiveField(14)
  int diamonds;

  @HiveField(15)
  int currentStreak;

  @HiveField(16)
  int longestStreak;

  @HiveField(17)
  List<String> badges;

  @HiveField(18)
  List<String> achievements;

  @HiveField(19)
  String? avatarPath;

  @HiveField(20)
  String theme; // 'dark', 'light', 'amoled'

  @HiveField(21)
  DateTime createdAt;

  @HiveField(22)
  DateTime? lastLoginDate;

  @HiveField(23)
  int totalTasksCompleted;

  @HiveField(24)
  int totalHabitsCompleted;

  @HiveField(26)
  double averageProductivity;

  @HiveField(27)
  String title; // earned through achievements

  UserModel({
    this.name = '',
    this.age = 0,
    this.occupation = '',
    List<String>? goals,
    this.wakeUpTime = '07:00',
    this.sleepTime = '23:00',
    List<String>? struggles,
    List<String>? longTermGoals,
    List<String>? currentHabits,
    List<String>? focusAreas,
    this.level = 1,
    this.totalXp = 0,
    this.currentXp = 0,
    this.coins = 0,
    this.diamonds = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    List<String>? badges,
    List<String>? achievements,
    this.avatarPath,
    this.theme = 'dark',
    DateTime? createdAt,
    this.lastLoginDate,
    this.totalTasksCompleted = 0,
    this.totalHabitsCompleted = 0,
    this.averageProductivity = 0.0,
    this.title = 'Beginner',
  })  : goals = goals ?? [],
        struggles = struggles ?? [],
        longTermGoals = longTermGoals ?? [],
        currentHabits = currentHabits ?? [],
        focusAreas = focusAreas ?? [],
        badges = badges ?? [],
        achievements = achievements ?? [],
        createdAt = createdAt ?? DateTime.now();

  int get xpForNextLevel => (50 * level * (level + 1)).toInt();

  double get xpProgress =>
      xpForNextLevel > 0 ? currentXp / xpForNextLevel : 0.0;

  bool get isOnboardingComplete => name.isNotEmpty;

  void addXp(int amount) {
    totalXp += amount;
    currentXp += amount;

    while (currentXp >= xpForNextLevel) {
      currentXp -= xpForNextLevel;
      level++;
    }
  }

  UserModel copyWith({
    String? name,
    int? age,
    String? occupation,
    List<String>? goals,
    String? wakeUpTime,
    String? sleepTime,
    List<String>? struggles,
    List<String>? longTermGoals,
    List<String>? currentHabits,
    List<String>? focusAreas,
    int? level,
    int? totalXp,
    int? currentXp,
    int? coins,
    int? diamonds,
    int? currentStreak,
    int? longestStreak,
    List<String>? badges,
    List<String>? achievements,
    String? avatarPath,
    String? theme,
    String? title,
  }) {
    return UserModel(
      name: name ?? this.name,
      age: age ?? this.age,
      occupation: occupation ?? this.occupation,
      goals: goals ?? List.from(this.goals),
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      sleepTime: sleepTime ?? this.sleepTime,
      struggles: struggles ?? List.from(this.struggles),
      longTermGoals: longTermGoals ?? List.from(this.longTermGoals),
      currentHabits: currentHabits ?? List.from(this.currentHabits),
      focusAreas: focusAreas ?? List.from(this.focusAreas),
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      currentXp: currentXp ?? this.currentXp,
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      badges: badges ?? List.from(this.badges),
      achievements: achievements ?? List.from(this.achievements),
      avatarPath: avatarPath ?? this.avatarPath,
      theme: theme ?? this.theme,
      createdAt: createdAt,
      title: title ?? this.title,
    );
  }
}
