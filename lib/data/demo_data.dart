import 'package:uuid/uuid.dart';
import 'models/task_model.dart';
import 'models/habit_model.dart';
import '../core/constants/app_constants.dart';

class DemoData {
  static const _uuid = Uuid();

  static List<TaskModel> generateTasks(List<String> focusAreas) {
    final now = DateTime.now();
    final tasks = <TaskModel>[];

    // Always add general starter tasks
    tasks.add(TaskModel(
      id: _uuid.v4(),
      title: 'Set up your workspace',
      description: 'Organize your desk and tools for productivity',
      priority: 'Medium',
      category: 'Productivity',
      difficulty: 'Easy',
      estimatedMinutes: 15,
      deadline: now,
      state: 'Not Started',
      progress: 0,
      createdAt: now,
      updatedAt: now,
    ));

    // Add area-specific tasks
    for (final area in focusAreas.take(3)) {
      switch (area.toLowerCase()) {
        case 'study':
        case 'learning':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Review notes from today',
            description: 'Go through what you learned and summarize key points',
            priority: 'Medium',
            category: 'Study',
            difficulty: 'Easy',
            estimatedMinutes: 20,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'fitness':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Do a 15-minute workout',
            description: 'Start small. Any movement counts.',
            priority: 'High',
            category: 'Fitness',
            difficulty: 'Easy',
            estimatedMinutes: 15,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'reading':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Read for 20 minutes',
            description: 'Pick up any book and read',
            priority: 'Medium',
            category: 'Reading',
            difficulty: 'Easy',
            estimatedMinutes: 20,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'health':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Drink 8 glasses of water',
            description: 'Stay hydrated throughout the day',
            priority: 'High',
            category: 'Health',
            difficulty: 'Easy',
            estimatedMinutes: 5,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'productivity':
        case 'discipline':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Complete your top priority task',
            description: 'Pick the one thing that matters most and do it',
            priority: 'High',
            category: 'Productivity',
            difficulty: 'Medium',
            estimatedMinutes: 30,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'creativity':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Spend 20 minutes on a creative project',
            description: 'Draw, write, design, or build something',
            priority: 'Medium',
            category: 'Creativity',
            difficulty: 'Easy',
            estimatedMinutes: 20,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'career':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Update your resume or portfolio',
            description: 'Add your latest achievements',
            priority: 'Medium',
            category: 'Career',
            difficulty: 'Easy',
            estimatedMinutes: 30,
            deadline: now.add(const Duration(days: 2)),
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'finance':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Track your expenses for today',
            description: 'Write down what you spent',
            priority: 'Low',
            category: 'Finance',
            difficulty: 'Easy',
            estimatedMinutes: 5,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'relationships':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: 'Send a thoughtful message to someone',
            description: 'Reach out to a friend or family member',
            priority: 'Medium',
            category: 'Relationships',
            difficulty: 'Easy',
            estimatedMinutes: 5,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
        case 'meditation':
        case 'mental health':
          tasks.add(TaskModel(
            id: _uuid.v4(),
            title: '5-minute breathing exercise',
            description: 'Sit quietly and focus on your breath',
            priority: 'Medium',
            category: 'Meditation',
            difficulty: 'Easy',
            estimatedMinutes: 5,
            deadline: now,
            state: 'Not Started',
            progress: 0,
            createdAt: now,
            updatedAt: now,
          ));
          break;
      }
    }

    return tasks;
  }

  static List<HabitModel> generateHabits(List<String> focusAreas) {
    final now = DateTime.now();
    final habits = <HabitModel>[];

    // Always add these core habits
    habits.add(HabitModel(
      id: _uuid.v4(),
      name: 'Morning Routine',
      icon: 'wb_sunny',
      color: '#FF9800',
      category: 'Health',
      frequency: 'Daily',
      difficulty: 'Easy',
      xpReward: 10,
      currentStreak: 0,
      longestStreak: 0,
      completionHistory: [],
      createdAt: now,
      isActive: true,
      totalCompletions: 0,
      targetPerDay: 1,
    ));

    habits.add(HabitModel(
      id: _uuid.v4(),
      name: 'Drink Water',
      icon: 'water_drop',
      color: '#2196F3',
      category: 'Health',
      frequency: 'Daily',
      difficulty: 'Easy',
      xpReward: 5,
      currentStreak: 0,
      longestStreak: 0,
      completionHistory: [],
      createdAt: now,
      isActive: true,
      totalCompletions: 0,
      targetPerDay: 1,
    ));

    // Area-specific habits
    for (final area in focusAreas.take(3)) {
      switch (area.toLowerCase()) {
        case 'study':
        case 'learning':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Study 30 min',
            icon: 'menu_book',
            color: '#4CAF50',
            category: 'Study',
            frequency: 'Daily',
            difficulty: 'Medium',
            xpReward: 15,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'fitness':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Exercise',
            icon: 'fitness_center',
            color: '#F44336',
            category: 'Fitness',
            frequency: 'Daily',
            difficulty: 'Medium',
            xpReward: 20,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'reading':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Read 20 min',
            icon: 'auto_stories',
            color: '#9C27B0',
            category: 'Reading',
            frequency: 'Daily',
            difficulty: 'Easy',
            xpReward: 10,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'productivity':
        case 'discipline':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Plan Tomorrow',
            icon: 'edit_calendar',
            color: '#FF5722',
            category: 'Productivity',
            frequency: 'Daily',
            difficulty: 'Easy',
            xpReward: 10,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'health':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Sleep by 11 PM',
            icon: 'bedtime',
            color: '#3F51B5',
            category: 'Health',
            frequency: 'Daily',
            difficulty: 'Medium',
            xpReward: 15,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'meditation':
        case 'mental health':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Meditate 5 min',
            icon: 'self_improvement',
            color: '#00BCD4',
            category: 'Meditation',
            frequency: 'Daily',
            difficulty: 'Easy',
            xpReward: 10,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'creativity':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Creative Practice',
            icon: 'palette',
            color: '#E91E63',
            category: 'Creativity',
            frequency: 'Daily',
            difficulty: 'Medium',
            xpReward: 15,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
        case 'finance':
          habits.add(HabitModel(
            id: _uuid.v4(),
            name: 'Track Expenses',
            icon: 'account_balance_wallet',
            color: '#4CAF50',
            category: 'Finance',
            frequency: 'Daily',
            difficulty: 'Easy',
            xpReward: 5,
            currentStreak: 0,
            longestStreak: 0,
            completionHistory: [],
            createdAt: now,
            isActive: true,
            totalCompletions: 0,
            targetPerDay: 1,
          ));
          break;
      }
    }

    return habits;
  }
}
