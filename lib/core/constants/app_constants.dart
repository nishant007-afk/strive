class AppConstants {
  static const String appName = 'Strive';
  static const String appTagline = 'Become Your Best Self';

  /// Single source for the version shown in the UI. Keep in step with
  /// `version:` in pubspec.yaml at release time.
  static const String appVersion = '1.0.60';

  // XP Rewards
  static const int xpCompleteTask = 20;
  static const int xpHardTask = 60;
  static const int xpWorkout = 50;
  static const int xpRead = 25;
  static const int xpMeditation = 20;
  static const int xpPerfectDay = 100;
  static const int xpDailyLogin = 10;

  // Level System
  static const int maxLevel = 100;
  static int xpForLevel(int level) => (50 * level * (level + 1)).toInt();

  // Streak Bonuses
  static const int streak7Bonus = 200;
  static const int streak30Bonus = 1000;
  static const int streak100Bonus = 5000;

  // Coin Rewards
  static const int coinsPerTask = 5;
  static const int coinsPerHabit = 3;
  static const int coinsPerStreak7 = 50;
  static const int coinsPerStreak30 = 200;
  static const int coinsPerStreakFreeze = 25;

  // Categories
  static const List<String> categories = [
    'Health',
    'Fitness',
    'Study',
    'Career',
    'Money',
    'Reading',
    'Meditation',
    'Relationships',
    'Social',
    'Discipline',
    'Mental Health',
    'Business',
    'Custom',
  ];

  // Priority Levels
  static const List<String> priorities = ['Low', 'Medium', 'High'];

  // Difficulty Levels
  static const List<String> difficulties = ['Easy', 'Medium', 'Hard'];

  // Mood Options
  static const List<Map<String, dynamic>> moods = [
    {'emoji': '', 'label': 'Great', 'value': 5},
    {'emoji': '', 'label': 'Good', 'value': 4},
    {'emoji': '', 'label': 'Okay', 'value': 3},
    {'emoji': '', 'label': 'Low', 'value': 2},
    {'emoji': '', 'label': 'Bad', 'value': 1},
  ];

  // Task States
  static const List<String> taskStates = [
    'Not Started',
    'In Progress',
    'Completed',
    'Skipped',
    'Missed',
    'Archived',
  ];

  // Habit Frequencies
  static const List<String> habitFrequencies = [
    'Daily',
    'Weekly',
    'Monthly',
  ];

  // Focus Durations
  static const List<int> pomodoroDurations = [15, 25, 30, 45, 60, 90];
  static const int breakDuration = 5;
  static const int longBreakDuration = 15;
}
