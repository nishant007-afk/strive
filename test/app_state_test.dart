import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:strive/data/models/task_model.dart';
import 'package:strive/data/models/habit_model.dart';
import 'package:strive/data/models/user_model.dart';
import 'package:strive/core/constants/app_constants.dart';

void main() {
  // Initialize Hive for testing with a temporary directory
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('hive_test_');
    Hive.init(dir.path);
    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(HabitModelAdapter());
    Hive.registerAdapter(UserModelAdapter());
  });

  tearDownAll(() async {
    await Hive.close();
  });

  // ─────────────────────────────────────
  // UserModel Tests
  // ─────────────────────────────────────
  group('UserModel Tests', () {
    test('should create default user with expected values', () {
      final user = UserModel();
      expect(user.name, '');
      expect(user.age, 0);
      expect(user.level, 1);
      expect(user.totalXp, 0);
      expect(user.currentXp, 0);
      expect(user.coins, 0);
      expect(user.diamonds, 0);
      expect(user.currentStreak, 0);
      expect(user.longestStreak, 0);
      expect(user.totalTasksCompleted, 0);
      expect(user.totalHabitsCompleted, 0);
      expect(user.isOnboardingComplete, false);
    });

    test('should detect onboarding complete when name is set', () {
      final user = UserModel(name: 'Alex');
      expect(user.isOnboardingComplete, true);
    });

    test('should add XP without leveling up', () {
      final user = UserModel();
      user.addXp(50); // needs 100 for level 2
      expect(user.totalXp, 50);
      expect(user.currentXp, 50);
      expect(user.level, 1);
    });

    test('should level up when enough XP is accumulated', () {
      final user = UserModel();
      user.addXp(100); // exactly level 1 threshold (50*1*2=100)
      expect(user.level, 2);
      expect(user.totalXp, 100);
    });

    test('should level up multiple times for large XP', () {
      final user = UserModel();
      // Level 1 → 2 needs 100, level 2 → 3 needs 300, total 400
      user.addXp(400);
      expect(user.level, greaterThanOrEqualTo(3));
      expect(user.totalXp, 400);
    });

    test('should calculate XP progress correctly', () {
      final user = UserModel();
      user.addXp(25);
      // xpForNextLevel for level 1 = 50*1*2 = 100
      expect(user.xpProgress, closeTo(0.25, 0.01));
    });

    test('should copy with modifications', () {
      final user = UserModel(name: 'John', level: 5, coins: 100);
      final updated = user.copyWith(name: 'Jane', level: 10);
      expect(updated.name, 'Jane');
      expect(updated.level, 10);
      expect(updated.coins, 100); // unchanged
      expect(user.name, 'John'); // original unchanged
    });
  });

  // ─────────────────────────────────────
  // TaskModel Tests
  // ─────────────────────────────────────
  group('TaskModel Tests', () {
    test('should create task with sensible defaults', () {
      final task = TaskModel(id: 't1', title: 'Read a book');
      expect(task.id, 't1');
      expect(task.title, 'Read a book');
      expect(task.description, '');
      expect(task.priority, 'Medium');
      expect(task.category, 'Custom');
      expect(task.difficulty, 'Medium');
      expect(task.state, 'Not Started');
      expect(task.progress, 0.0);
      expect(task.isCompleted, false);
      expect(task.isOverdue, false);
      expect(task.isRecurring, false);
      expect(task.subtasks, isEmpty);
      expect(task.labels, isEmpty);
    });

    test('should calculate XP based on difficulty', () {
      expect(TaskModel(id: '1', title: 'a', difficulty: 'Easy').xpForTask, 10);
      expect(TaskModel(id: '2', title: 'a', difficulty: 'Medium').xpForTask, 20);
      expect(TaskModel(id: '3', title: 'a', difficulty: 'Hard').xpForTask, 40);
      expect(TaskModel(id: '4', title: 'a', difficulty: 'Expert').xpForTask, 60);
    });

    test('should detect completed tasks', () {
      final task = TaskModel(id: '1', title: 'Done').copyWith(
        state: 'Completed',
        progress: 1.0,
      );
      expect(task.isCompleted, true);
    });

    test('should detect overdue tasks', () {
      final task = TaskModel(
        id: '1',
        title: 'Overdue',
        deadline: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(task.isOverdue, true);
    });

    test('should not be overdue if completed', () {
      final task = TaskModel(
        id: '1',
        title: 'Done',
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        state: 'Completed',
      );
      expect(task.isOverdue, false);
    });

    test('should copy with modifications', () {
      final task = TaskModel(id: '1', title: 'Original', priority: 'Low');
      final updated = task.copyWith(title: 'Updated', priority: 'High');
      expect(updated.title, 'Updated');
      expect(updated.priority, 'High');
      expect(task.title, 'Original');
    });

    test('should track subtasks', () {
      final task = TaskModel(
        id: '1',
        title: 'Project',
        subtasks: ['Step 1', 'Step 2', 'Step 3'],
      );
      expect(task.subtasks.length, 3);
    });

    test('should handle deadline formatting', () {
      final task = TaskModel(
        id: '1',
        title: 'Future',
        deadline: DateTime.now().add(const Duration(hours: 2)),
      );
      expect(task.deadline!.isAfter(DateTime.now()), true);
    });
  });

  // ─────────────────────────────────────
  // HabitModel Tests
  // ─────────────────────────────────────
  group('HabitModel Tests', () {
    test('should create habit with defaults', () {
      final habit = HabitModel(id: 'h1', name: 'Drink Water');
      expect(habit.id, 'h1');
      expect(habit.name, 'Drink Water');
      expect(habit.icon, '⭐');
      expect(habit.frequency, 'Daily');
      expect(habit.difficulty, 'Medium');
      expect(habit.currentStreak, 0);
      expect(habit.longestStreak, 0);
      expect(habit.totalCompletions, 0);
      expect(habit.isActive, true);
      expect(habit.isCompletedToday, false);
      expect(habit.completionHistory, isEmpty);
    });

    test('should detect completion today', () {
      final habit = HabitModel(id: '1', name: 'Read');
      habit.completionHistory.add(DateTime.now());
      expect(habit.isCompletedToday, true);
    });

    test('should not be completed today if completed yesterday', () {
      final habit = HabitModel(id: '1', name: 'Read');
      habit.completionHistory
          .add(DateTime.now().subtract(const Duration(days: 1)));
      expect(habit.isCompletedToday, false);
    });

    test('should calculate consistency rate', () {
      final habit = HabitModel(
        id: '1',
        name: 'Read',
        totalCompletions: 7,
        completionHistory: List.generate(7, (i) => DateTime.now().subtract(Duration(days: i))),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      );
      expect(habit.consistencyRate, closeTo(0.7, 0.15));
    });

    test('should return 0 consistency for no completions', () {
      final habit = HabitModel(id: '1', name: 'New');
      expect(habit.consistencyRate, 0.0);
    });

    test('should copy with modifications', () {
      final habit = HabitModel(id: '1', name: 'Read', currentStreak: 3);
      final updated = habit.copyWith(name: 'Write', currentStreak: 7);
      expect(updated.name, 'Write');
      expect(updated.currentStreak, 7);
      expect(habit.name, 'Read');
      expect(habit.currentStreak, 3);
    });
  });

  // ─────────────────────────────────────
  // AppConstants Tests
  // ─────────────────────────────────────
  group('AppConstants Tests', () {
    test('should define correct XP rewards', () {
      expect(AppConstants.xpCompleteTask, 20);
      expect(AppConstants.xpHardTask, 60);
      expect(AppConstants.xpWorkout, 50);
      expect(AppConstants.xpRead, 25);
      expect(AppConstants.xpMeditation, 20);
      expect(AppConstants.xpPerfectDay, 100);
      expect(AppConstants.xpDailyLogin, 10);
    });

    test('should calculate XP for each level', () {
      expect(AppConstants.xpForLevel(1), 100);
      expect(AppConstants.xpForLevel(2), 300);
      expect(AppConstants.xpForLevel(5), 1500);
      expect(AppConstants.xpForLevel(10), 5500);
    });

    test('should have all 13 categories', () {
      expect(AppConstants.categories.length, 13);
      expect(AppConstants.categories, contains('Health'));
      expect(AppConstants.categories, contains('Fitness'));
      expect(AppConstants.categories, contains('Study'));
      expect(AppConstants.categories, contains('Career'));
      expect(AppConstants.categories, contains('Mental Health'));
      expect(AppConstants.categories, contains('Custom'));
    });

    test('should have 5 mood options', () {
      expect(AppConstants.moods.length, 5);
      expect(AppConstants.moods.first['emoji'], '😄');
      expect(AppConstants.moods.last['emoji'], '😢');
    });

    test('should have 6 task states', () {
      expect(AppConstants.taskStates.length, 6);
      expect(AppConstants.taskStates, contains('Not Started'));
      expect(AppConstants.taskStates, contains('Completed'));
      expect(AppConstants.taskStates, contains('Archived'));
    });

    test('should have quotes available', () {
      expect(AppConstants.quotes.isNotEmpty, true);
      expect(AppConstants.quotes.length, greaterThanOrEqualTo(5));
    });

    test('should have streak bonuses defined', () {
      expect(AppConstants.streak7Bonus, 200);
      expect(AppConstants.streak30Bonus, 1000);
      expect(AppConstants.streak100Bonus, 5000);
    });
  });

  // ─────────────────────────────────────
  // Hive Persistence Tests
  // ─────────────────────────────────────
  group('Hive Persistence Tests', () {
    test('should save and retrieve tasks', () async {
      final box = await Hive.openBox<TaskModel>('test_tasks');
      final task = TaskModel(id: 'p1', title: 'Persist Me');
      await box.add(task);

      expect(box.length, 1);
      expect(box.getAt(0)!.title, 'Persist Me');

      await box.clear();
      await box.close();
    });

    test('should save and retrieve habits', () async {
      final box = await Hive.openBox<HabitModel>('test_habits');
      final habit = HabitModel(id: 'p1', name: 'Persist Habit');
      await box.add(habit);

      expect(box.length, 1);
      expect(box.getAt(0)!.name, 'Persist Habit');

      await box.clear();
      await box.close();
    });

    test('should save and retrieve user model', () async {
      final box = await Hive.openBox<UserModel>('test_user');
      final user = UserModel(name: 'PersistUser', level: 7);
      await box.put('current', user);

      final retrieved = box.get('current')!;
      expect(retrieved.name, 'PersistUser');
      expect(retrieved.level, 7);

      await box.clear();
      await box.close();
    });
  });
}
