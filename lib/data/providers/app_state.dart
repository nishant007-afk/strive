import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../models/habit_model.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';
import '../demo_data.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/services/sync_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/xp_engine.dart';
import '../../core/services/habit_streak.dart';
import '../../core/services/sync_coordinator.dart';
import '../repositories/hive_store.dart';

class AppState extends ChangeNotifier {
  final StriveRpg rpg = StriveRpg();
  final HiveStore _store = HiveStore();
  Box<UserModel> get _userBox => _store.userBox;
  Box<TaskModel> get _taskBox => _store.taskBox;
  Box<HabitModel> get _habitBox => _store.habitBox;
  Box get _settingsBox => _store.settingsBox;

  late final SyncCoordinator _sync = SyncCoordinator(
    tokenProvider: () async => authToken,
    snapshotBuilder: () => jsonEncode(SyncService.buildSnapshot(this)),
    currentRev: () => cloudRev,
    onRevChanged: (v) => cloudRev = v,
    shouldPush: () => _authed && !_isLoading && !_restoring,
  );

  // Per-account isolation: per-user Hive boxes and settings keys carry a
  // "_<uid>" suffix. ThemeMode and auth* keys stay device-global.
  String? _activeUid;
  String s(String base) => _activeUid == null ? base : '${base}_$_activeUid';

  UserModel? _currentUser;
  List<TaskModel> _tasks = [];
  List<HabitModel> _habits = [];

  bool _isLoading = true;
  bool _switching = false;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _isFirstLaunch = true;
  bool notificationsCleared = false;

  // Notification preferences
  bool _pushNotifications = true;
  bool _habitReminders = true;
  bool _dailyMotivation = true;
  bool _aiInsights = true;
  int _streakFreeze = 0;
  int _unreadNotificationCount = 3;
  // AI conversation history
  List<Map<String, dynamic>> _aiConversations = [];
  List<Map<String, String>> _aiCurrentMessages = [];
  String _aiCurrentTitle = 'New Conversation';

  // Cloud sync state (debounce/push owned by SyncCoordinator)
  bool _restoring = false;
  bool _authed = false;

  List<Map<String, dynamic>> get aiConversations => _aiConversations;
  List<Map<String, String>> get aiCurrentMessages => _aiCurrentMessages;
  String get aiCurrentTitle => _aiCurrentTitle;

  // Getters
  UserModel? get currentUser => _currentUser;
  List<TaskModel> get tasks => _tasks;
  List<HabitModel> get habits => _habits;
  bool get isLoading => _isLoading;
  bool get sessionReady => !_isLoading && !_switching;
  ThemeMode get themeMode => _themeMode;
  String? get authEmail =>
      _isLoading ? null : (_settingsBox.get('authEmail') as String?);
  bool get authEmailIsSet => authEmail != null;
  bool get isOnboardingComplete => _currentUser?.isOnboardingComplete ?? false;
  bool get isFirstLaunch => _isFirstLaunch;
  int get unreadNotificationCount => _unreadNotificationCount;

  // Auth/session
  String? _authTokenCache;
  String? _authUidCache;
  String? get authToken => _isLoading ? null : _authTokenCache;
  String? get authUid => _isLoading ? null : _authUidCache;
  bool get isAuthed => _authed;
  String get cloudRevKey => s('cloudRev');
  int get cloudRev => _settingsBox.get(cloudRevKey, defaultValue: 0) as int;
  set cloudRev(int value) => _settingsBox.put(cloudRevKey, value);

  // Notification preference getters
  bool get pushNotifications => _pushNotifications;
  bool get habitReminders => _habitReminders;
  bool get dailyMotivation => _dailyMotivation;
  bool get aiInsights => _aiInsights;
  bool get streakFreeze => _streakFreeze > 0;
  int get streakFreezeCredits => _streakFreeze;

  List<TaskModel> get todayTasks {
    final now = DateTime.now();
    return _tasks.where((t) {
      if (t.deadline != null) {
        return t.deadline!.year == now.year &&
            t.deadline!.month == now.month &&
            t.deadline!.day == now.day;
      }
      return false;
    }).toList();
  }

  List<TaskModel> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted && t.state != 'Archived').toList();

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  int get todayCompletedCount => todayTasks.where((t) => t.isCompleted).length;

  double get dailyProgress {
    if (todayTasks.isEmpty) return 0.0;
    return todayCompletedCount / todayTasks.length;
  }

  int get activeHabitsCompletedToday =>
      _habits.where((h) => h.isActive && h.isCompletedToday).length;

  double get habitCompletionRate {
    final activeHabits = _habits.where((h) => h.isActive).toList();
    if (activeHabits.isEmpty) return 0.0;
    return activeHabitsCompletedToday / activeHabits.length;
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  // RPG layer
  bool get onboardV2Done => rpg.onboardV2Done;

  String attrForKeyword(String text) {
    final s = text.toLowerCase();
    String pick(Map<String, List<String>> map, String fallback) {
      for (final entry in map.entries) {
        for (final kw in entry.value) {
          if (s.contains(kw.toLowerCase())) return entry.key;
        }
      }
      return fallback;
    }

    final out = pick(const {
      'academics': [
        'exam',
        'study',
        'assignment',
        'homework',
        'class',
        'chapter',
        'revision',
        'subject',
        'school',
        'college',
        'gpa',
        'grade'
      ],
      'fitness': [
        'workout',
        'gym',
        'exercise',
        'run',
        'push up',
        'walk',
        'training',
        'protein'
      ],
      'sleep': ['sleep', 'bedtime', 'wake up', 'morning routine', 'nap'],
      'digital': [
        'screen time',
        'social media',
        'youtube',
        'instagram',
        'game',
        'phone',
        'scroll',
        'notification'
      ],
      'confidence': [
        'confidence',
        'posture',
        'eye contact',
        'speak',
        'presentation',
        'talk'
      ],
      'social': [
        'friend',
        'conversation',
        'hello',
        'compliment',
        'group',
        'invite',
        'lunch'
      ],
      'style': ['outfit', 'clothes', 'wardrobe', 'wear', 'fit check', 'style'],
      'grooming': ['hair', 'beard', 'nails', 'fragrance', 'shower', 'oral'],
      'skincare': ['skin', 'cleanser', 'moisturizer', 'sunscreen', 'acne'],
      'money': ['money', 'spend', 'save', 'budget', 'expense'],
      'knowledge': ['read', 'book', 'learn', 'course'],
      'discipline': [
        'discipline',
        'routine',
        'consistency',
        'no snooze',
        'non negotiable'
      ],
    }, '');
    if (out.isNotEmpty) return out;
    final areas = rpg.focusAreas;
    if (areas.isNotEmpty) return kAreaToAttr[areas.first] ?? 'growth';
    return 'growth';
  }

  List<Map<String, dynamic>> get todayQuests {
    final quests = <Map<String, dynamic>>[];
    final pending = pendingTasks;
    for (final t in pending.where((t) => t.isOverdue).take(1)) {
      quests.add({
        'kind': 'task',
        'id': t.id,
        'title': t.title,
        'xp': t.xpForTask,
        'attr': attrForKeyword('${t.category} ${t.title}'),
        'overdue': true,
        'subtitle': 'Overdue',
      });
    }
    var missionSlots = 3;
    for (final p in rpg.activePrograms) {
      if (missionSlots == 0) break;
      final mi = rpg.currentMissionIndex(p);
      if (mi < 0) continue;
      final m = StriveRpg.missionsOf(p['id'] as String)[mi];
      quests.add({
        'kind': 'mission',
        'id': p['id'],
        'title': m['title'] as String,
        'xp': (m['xp'] as num).toInt(),
        'attr': p['attr'] as String,
        'subtitle': p['title'] as String,
      });
      missionSlots--;
    }
    var taskSlots = 2;
    for (final t in pending) {
      if (taskSlots == 0) break;
      if (t.isOverdue || quests.any((q) => q['id'] == t.id)) continue;
      quests.add({
        'kind': 'task',
        'id': t.id,
        'title': t.title,
        'xp': t.xpForTask,
        'attr': attrForKeyword('${t.category} ${t.title}'),
      });
      taskSlots--;
    }
    for (final h in habits) {
      if (h.isActive && !h.isCompletedToday) {
        quests.add({
          'kind': 'habit',
          'id': h.id,
          'title': h.name,
          'xp': h.xpReward,
          'attr': attrForKeyword('${h.category} ${h.name}'),
          'subtitle':
              h.currentStreak > 0 ? '${h.currentStreak} day streak' : null,
        });
        break;
      }
    }
    return quests.take(6).toList();
  }

  Future<void> completeQuest(Map<String, dynamic> quest) async {
    switch (quest['kind']) {
      case 'task':
        await completeTask(quest['id'] as String);
        break;
      case 'habit':
        await toggleHabit(quest['id'] as String);
        break;
      case 'mission':
        await completeMissionQuest(quest['id'] as String);
        break;
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>?> completeMissionQuest(String programId) async {
    final res = await rpg.completeMission(programId);
    if (res == null) return null;
    final mission = res['mission'] as Map<String, dynamic>;
    final prog = res['program'] as Map<String, dynamic>;
    final xp = (mission['xp'] as num).toInt();
    if (_currentUser != null) XpEngine.applyToUser(_currentUser!, xp);
    _currentUser?.coins += AppConstants.coinsPerTask;
    await _userBox.put('current', _currentUser!);
    await rpg.addXpEvent(xp, prog['title'] as String, prog['attr'] as String);
    notifyListeners();
    return res;
  }

  Future<void> addProgramFromCatalog(String catalogId) async {
    await rpg.addProgram(catalogId);
    notifyListeners();
  }

  Future<void> addChallengeReward(int xp, String attr) async {
    if (_currentUser != null) XpEngine.applyToUser(_currentUser!, xp);
    _currentUser?.coins += 3;
    await _userBox.put('current', _currentUser!);
    await rpg.addXpEvent(xp, 'Challenge', attr);
    notifyListeners();
  }

  Future<void> addFocusArea(String area) async {
    await rpg.addFocusArea(area);
    notifyListeners();
  }

  // Initialize
  Future<void> initialize() async {
    await _store.openSettings();

    // Device session decides which per-account stores to open.
    final token = await AuthService.readToken();
    final uid = await AuthService.readUid();
    _authTokenCache = token;
    _authUidCache = uid;
    _activeUid =
        (token != null && token.isNotEmpty && uid != null && uid.isNotEmpty)
            ? uid
            : null;

    await _openAccountBoxes();

    _currentUser = _userBox.get('current');
    _tasks = _taskBox.values.toList();
    _tasks.removeWhere((t) => t.title == 'Plan your first week');
    _habits = _habitBox.values.toList();

    // Load theme
    final themeName = _settingsBox.get('themeMode', defaultValue: 'system');
    switch (themeName) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'system':
        _themeMode = ThemeMode.system;
        break;
      default:
        _themeMode = ThemeMode.dark;
    }

    // Load first launch
    _isFirstLaunch = _settingsBox.get('isFirstLaunch', defaultValue: true);

    // Load notification preferences
    _pushNotifications =
        _settingsBox.get('pushNotifications', defaultValue: true);
    _habitReminders = _settingsBox.get('habitReminders', defaultValue: true);
    _dailyMotivation = _settingsBox.get('dailyMotivation', defaultValue: true);
    _aiInsights = _settingsBox.get('aiInsights', defaultValue: true);
    _streakFreeze = _settingsBox.get('streakFreeze', defaultValue: 0) as int;
    _unreadNotificationCount = _settingsBox.get('unreadCount', defaultValue: 0);
    notificationsCleared =
        _settingsBox.get('notificationsCleared', defaultValue: false);

    if (_currentUser == null) {
      _currentUser = UserModel();
      await _userBox.put('current', _currentUser!);
    }

    loadAiConversations();
    loadNotifications();
    _isLoading = false;
    notifyListeners();

    // Cloud session: silently pull latest state if a token is present.
    if (_activeUid != null && token != null && token.isNotEmpty) {
      _authed = true;
      _initialCloudPull(token);
    }

    await NotificationService.instance.init();
    if (isOnboardingComplete) {
      await NotificationService.instance.requestPermissions();
      await _rescheduleNotifications();
    }
  }

  /// Re-reads cached data from the Hive boxes and notifies listeners.
  /// Used by pull-to-refresh on list screens so the UI picks up any
  /// externally-written changes without re-opening the stores.
  Future<void> refresh() async {
    _tasks = _taskBox.values.toList();
    _tasks.removeWhere((t) => t.title == 'Plan your first week');
    _habits = _habitBox.values.toList();
    _currentUser = _userBox.get('current');
    loadAiConversations();
    loadNotifications();
    notifyListeners();
  }

  Future<void> _openAccountBoxes() => _store.openAccount(_activeUid, rpg);

  Future<void> _closeAccountBoxes() => _store.closeAccount(rpg);

  // Per-account switch -------------------------------------------------------

  /// Switches the live stores to the account stored in settings, or performs
  /// signed-out cleanup when no valid session exists. Migrates single-user-era
  /// legacy data into this account's stores on first entry.
  Future<void> switchToAuthedUser() async {
    final token = await AuthService.readToken();
    final uid = await AuthService.readUid();
    _authTokenCache = token;
    _authUidCache = uid;
    if (token == null || token.isEmpty || uid == null || uid.isEmpty) {
      await _signedOutCleanup();
      return;
    }
    if (_activeUid == uid) return;

    _switching = true;
    notifyListeners();
    await _closeAccountBoxes();
    _activeUid = uid;
    await _openAccountBoxes();
    await _migrateLegacyDataIfNeeded(uid);

    _currentUser = _userBox.get('current');
    if (_currentUser == null) {
      _currentUser = UserModel();
      await _userBox.put('current', _currentUser!);
    }
    _tasks = _taskBox.values.toList();
    _tasks.removeWhere((t) => t.title == 'Plan your first week');
    _habits = _habitBox.values.toList();

    loadAiConversations();
    _authed = true;

    _initialCloudPull(token);
    await _rescheduleNotifications();
    _switching = false;
    notifyListeners();
  }

  /// Shared signed-out cleanup: close per-user boxes and drop in-memory state.
  Future<void> handleSignedOut() => _signedOutCleanup();

  Future<void> _signedOutCleanup() async {
    _sync.cancelPending();
    SyncService.conflict.value = null;
    try {
      await NotificationService.instance.cancelAllApp();
    } catch (_) {}
    await _closeAccountBoxes();
    _activeUid = null;
    _currentUser = null;
    _tasks = [];
    _habits = [];
    _authTokenCache = null;
    _authUidCache = null;
    _authed = false;
    _aiConversations = [];
    _savedConversations = [];
    _aiCurrentMessages = [];
    notifyListeners();
  }

  /// One-time copy of legacy unsuffixed single-user data into this uid's
  /// suffixed boxes. Legacy data belongs to the first signer on the device.
  Future<void> _migrateLegacyDataIfNeeded(String uid) async {
    final flagKey = 'migrated_$uid';
    if (_settingsBox.get(flagKey, defaultValue: false) == true) return;
    try {
      final suffixedUserEmpty = _userBox.get('current') == null;
      var legacyNonEmpty = false;
      Box<UserModel>? legacyUser;
      Box<TaskModel>? legacyTasks;
      Box<HabitModel>? legacyHabits;
      if (await Hive.boxExists('user')) {
        legacyUser = await Hive.openBox<UserModel>('user');
        if (legacyUser.isNotEmpty) legacyNonEmpty = true;
      }
      if (await Hive.boxExists('tasks')) {
        legacyTasks = await Hive.openBox<TaskModel>('tasks');
        if (legacyTasks.isNotEmpty) legacyNonEmpty = true;
      }
      if (await Hive.boxExists('habits')) {
        legacyHabits = await Hive.openBox<HabitModel>('habits');
        if (legacyHabits.isNotEmpty) legacyNonEmpty = true;
      }
      if (legacyNonEmpty && suffixedUserEmpty) {
        final u = legacyUser?.get('current');
        if (u != null) {
          await _userBox.put('current', u);
        }
        if (legacyTasks != null) {
          await _taskBox.clear();
          for (final t in legacyTasks.values.toList()) {
            await _taskBox.add(t);
          }
        }
        if (legacyHabits != null) {
          await _habitBox.clear();
          for (final h in legacyHabits.values.toList()) {
            await _habitBox.add(h);
          }
        }
      }
    } catch (_) {}
    await _settingsBox.put(flagKey, true);
  }

  Future<void> _rescheduleNotifications() async {
    try {
      await NotificationService.instance.cancelAllApp();
      if (!_pushNotifications) return;

      if (_dailyMotivation) {
        await NotificationService.instance.scheduleDaily(
          NotificationService.dailyRecapId,
          'Strive',
          "Today's quests are waiting",
          20,
          0,
        );
      }

      if (_aiInsights) {
        await NotificationService.instance.scheduleWeekly(
          NotificationService.weeklyReviewId,
          'Strive',
          'Weekly Review is ready',
          DateTime.monday,
          10,
          0,
        );
      }

      if (_habitReminders) {
        for (final habit in _habits.where((h) => h.isActive)) {
          for (final time in habit.reminderTimes) {
            final parts = time.split(':');
            if (parts.length != 2) continue;
            final hour = int.tryParse(parts[0].trim());
            final minute = int.tryParse(parts[1].trim());
            if (hour == null || minute == null) continue;
            await NotificationService.instance.scheduleDaily(
              NotificationService.habitReminderId(habit.id, time),
              habit.name,
              'Keep the chain going.',
              hour,
              minute,
            );
          }
        }

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final exams = ((rpg.academics['exams'] as List?) ?? []);
        for (final raw in exams) {
          if (raw is! Map) continue;
          final exam = Map<String, dynamic>.from(raw);
          final dateIso = exam['dateIso']?.toString() ?? '';
          final date = DateTime.tryParse(dateIso);
          if (date == null) continue;
          final examDay = DateTime(date.year, date.month, date.day);
          final daysLeft = examDay.difference(today).inDays;
          if (daysLeft < 0 || daysLeft > 30) continue;
          final name = exam['name']?.toString() ?? 'Exam';
          for (final d in const [7, 1]) {
            if (daysLeft < d) continue;
            await NotificationService.instance.scheduleOneShot(
              NotificationService.examReminderId(name, dateIso, d),
              '$name in $d days',
              'Your exam is coming up. Stay consistent.',
              DateTime(examDay.year, examDay.month, examDay.day - d, 9),
            );
          }
        }
      }
    } catch (_) {}
  }

  // Theme
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    String themeName;
    switch (mode) {
      case ThemeMode.light:
        themeName = 'light';
        break;
      case ThemeMode.system:
        themeName = 'system';
        break;
      default:
        themeName = 'dark';
    }
    try {
      await _settingsBox.put('themeMode', themeName);
    } catch (_) {}
    _currentUser?.theme = themeName;
    if (_currentUser != null) {
      try {
        await _userBox.put('current', _currentUser!);
      } catch (_) {}
    }
    notifyListeners();
  }

  // Account session marker (on-device auth)
  Future<void> setAuthEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _settingsBox.delete('authEmail');
    } else {
      await _settingsBox.put('authEmail', email);
    }
    _authTokenCache = await AuthService.readToken();
    _authUidCache = await AuthService.readUid();
    notifyListeners();
  }

  // First launch
  Future<void> completeFirstLaunch() async {
    _isFirstLaunch = false;
    await _settingsBox.put('isFirstLaunch', false);
    notifyListeners();
  }

  // Clear all local data and restore first-run state
  Future<void> clearAllData() async {
    await AuthService.clearSecureSession();
    _authTokenCache = null;
    _authUidCache = null;
    await NotificationService.instance.cancelAllApp();
    await _userBox.clear();
    await _taskBox.clear();
    await _habitBox.clear();
    await _settingsBox.clear();

    for (final name in const ['strive_rpg', 'mood_checkins', 'feature_tips']) {
      if (await Hive.boxExists(name)) {
        final box = await Hive.openBox(name);
        await box.clear();
      }
    }

    // Fully drop the active account's per-user stores (incl. RPG history).
    if (_activeUid != null) {
      final uid = _activeUid!;
      await rpg.close();
      for (final name in [
        s('user'),
        s('tasks'),
        s('habits'),
        'strive_rpg_$uid'
      ]) {
        if (await Hive.boxExists(name)) {
          final box = await Hive.openBox(name);
          await box.clear();
        }
      }
    }

    _tasks = [];
    _habits = [];
    _notifications = [];
    _aiConversations = [];
    _savedConversations = [];
    _aiCurrentMessages = [];

    await initialize();
  }

  // Notification preferences
  Future<void> setPushNotifications(bool value) async {
    _pushNotifications = value;
    await _settingsBox.put('pushNotifications', value);
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setHabitReminders(bool value) async {
    _habitReminders = value;
    await _settingsBox.put('habitReminders', value);
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setDailyMotivation(bool value) async {
    _dailyMotivation = value;
    await _settingsBox.put('dailyMotivation', value);
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setAiInsights(bool value) async {
    _aiInsights = value;
    await _settingsBox.put('aiInsights', value);
    await _rescheduleNotifications();
    notifyListeners();
  }

  /// Activates the streak freeze (one credit, costs [AppConstants.coinsPerStreakFreeze])
  /// or cancels it.
  Future<void> setStreakFreeze(bool value) async {
    if (value && _streakFreeze < 1) {
      if ((_currentUser?.coins ?? 0) < AppConstants.coinsPerStreakFreeze) return;
      _currentUser!.coins -= AppConstants.coinsPerStreakFreeze;
      await _userBox.put('current', _currentUser!);
      _streakFreeze = 1;
    }
    if (!value) _streakFreeze = 0;
    await _settingsBox.put('streakFreeze', _streakFreeze);
    notifyListeners();
  }

  // Notification count
  void markNotificationsRead() {
    _unreadNotificationCount = 0;
    _settingsBox.put('unreadCount', 0);
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    _unreadNotificationCount = 0;
    _settingsBox.put('unreadCount', 0);
    _settingsBox.put('notificationsCleared', true);
    notifyListeners();
  }

  // Onboarding
  Future<void> completeOnboarding({
    required String name,
    required int age,
    required String occupation,
    required List<String> goals,
    required String wakeUpTime,
    required String sleepTime,
    required List<String> struggles,
    required List<String> longTermGoals,
    required List<String> focusAreas,
  }) async {
    _currentUser = _currentUser?.copyWith(
      name: name,
      age: age,
      occupation: occupation,
      goals: goals,
      wakeUpTime: wakeUpTime,
      sleepTime: sleepTime,
      struggles: struggles,
      longTermGoals: longTermGoals,
      focusAreas: focusAreas,
    );
    await _userBox.put('current', _currentUser!);

    // Generate demo data
    if (!hasDemoData) {
      final demoTasks = DemoData.generateTasks(focusAreas);
      for (final task in demoTasks) {
        _tasks.add(task);
        await _taskBox.add(task);
      }
      final demoHabits = DemoData.generateHabits(focusAreas);
      for (final habit in demoHabits) {
        _habits.add(habit);
        await _habitBox.add(habit);
      }
      markDemoDataCreated();
    }

    await NotificationService.instance.requestPermissions();
    _rescheduleNotifications();

    notifyListeners();
  }

  // Tasks
  Future<void> addTask(TaskModel task) async {
    _tasks.add(task);
    await _taskBox.add(task);
    notifyListeners();
  }

  Future<void> updateTask(TaskModel task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      await _taskBox.putAt(index, task);
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks.removeAt(index);
      await _taskBox.deleteAt(index);
      notifyListeners();
    }
  }

  Future<void> completeTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      if (task.isCompleted) return;
      final updated = task.copyWith(
        state: 'Completed',
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      _tasks[index] = updated;
      await _taskBox.putAt(index, updated);

      if (_currentUser != null) {
        XpEngine.applyToUser(_currentUser!, updated.xpForTask);
      }
      _currentUser!.totalTasksCompleted++;
      _currentUser!.coins += AppConstants.coinsPerTask;
      await _userBox.put('current', _currentUser!);
      await rpg.addXpEvent(updated.xpForTask, 'Quest',
          attrForKeyword('${updated.category} ${updated.title}'));
      notifyListeners();
    }
  }

  // Habits
  Future<void> addHabit(HabitModel habit) async {
    _habits.add(habit);
    await _habitBox.add(habit);
    notifyListeners();
  }

  Future<void> updateHabit(HabitModel habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _habitBox.putAt(index, habit);
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      _habits.removeAt(index);
      await _habitBox.deleteAt(index);
      notifyListeners();
    }
  }

  Future<void> toggleHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final now = DateTime.now();

      if (habit.isCompletedToday) {
        habit.completionHistory.removeWhere((date) =>
            date.year == now.year &&
            date.month == now.month &&
            date.day == now.day);
        habit.todayCount = (habit.todayCount - 1).clamp(0, habit.targetPerDay);

        // Decrease coins and XP when unmarking
        final coinsToDeduct = AppConstants.coinsPerHabit;
        if ((_currentUser?.coins ?? 0) >= coinsToDeduct) {
          _currentUser?.coins -= coinsToDeduct;
        }
        final xpToDeduct = habit.xpReward;
        if ((_currentUser?.currentXp ?? 0) >= xpToDeduct) {
          _currentUser?.currentXp -= xpToDeduct;
        } else {
          _currentUser?.currentXp = 0;
        }
        if ((_currentUser?.totalHabitsCompleted ?? 0) > 0) {
          _currentUser?.totalHabitsCompleted--;
        }
        await _userBox.put('current', _currentUser!);
      } else {
        habit.completionHistory.add(now);
        habit.todayCount++;
        habit.totalCompletions++;

        final streakResult = HabitStreak.decide(
          history: habit.completionHistory,
          today: now,
          previousStreak: habit.currentStreak,
          freezeCredits: _streakFreeze,
        );
        if (streakResult.continues) {
          habit.currentStreak++;
        }
        if (streakResult.freezeConsumed > 0) {
          _streakFreeze -= streakResult.freezeConsumed;
          await _settingsBox.put('streakFreeze', _streakFreeze);
        }

        if (habit.currentStreak > habit.longestStreak) {
          habit.longestStreak = habit.currentStreak;
        }

        if (_currentUser != null) {
          XpEngine.applyToUser(_currentUser!, habit.xpReward);
        }
        _currentUser?.totalHabitsCompleted++;
        _currentUser?.coins += AppConstants.coinsPerHabit;
        await _userBox.put('current', _currentUser!);
        await rpg.addXpEvent(habit.xpReward, 'Routine',
            attrForKeyword('${habit.category} ${habit.name}'));
      }

      _habits[index] = habit;
      await _habitBox.putAt(index, habit);
      notifyListeners();
    }
  }

  // Helpers
  String generateId() => const Uuid().v4();

  double get dailyScore {
    double score = 0;
    score += dailyProgress * 35;
    score += habitCompletionRate * 35;
    score += (_currentUser?.currentStreak ?? 0) > 0 ? 30 : 0;
    return score.clamp(0, 100);
  }

  // AI Conversation methods - stored as simple List<List<Map>>
  List<List<Map<String, String>>> _savedConversations = [];
  List<List<Map<String, String>>> get savedConversations => _savedConversations;

  void saveAiConversation() {
    if (_aiCurrentMessages.length > 1) {
      // Check if we're updating an existing conversation by title
      final existingIndex =
          _aiConversations.indexWhere((c) => c['title'] == _aiCurrentTitle);
      if (existingIndex != -1) {
        // Update existing
        _savedConversations[existingIndex] = List.from(
            _aiCurrentMessages.map((m) => Map<String, String>.from(m)));
        _aiConversations[existingIndex]['messages'] =
            _savedConversations[existingIndex];
      } else {
        // Add new
        _savedConversations.add(List.from(
            _aiCurrentMessages.map((m) => Map<String, String>.from(m))));
        _aiConversations.add({
          'title': _aiCurrentTitle,
          'time': DateTime.now().toIso8601String(),
          'index': _savedConversations.length - 1,
        });
      }
      _settingsBox.put(s('aiConvData'), _savedConversations);
      _settingsBox.put(s('aiConvMeta'), _aiConversations);
      notifyListeners();
    }
  }

  void loadAiConversations() {
    try {
      final savedData =
          _settingsBox.get(s('aiConvData'), defaultValue: <dynamic>[]);
      final savedMeta =
          _settingsBox.get(s('aiConvMeta'), defaultValue: <dynamic>[]);
      if (savedData is List) {
        _savedConversations = savedData.map((conv) {
          if (conv is List) {
            return conv.map((m) {
              if (m is Map) {
                return Map<String, String>.from(
                    m.map((k, v) => MapEntry(k.toString(), v.toString())));
              }
              return <String, String>{};
            }).toList();
          }
          return <Map<String, String>>[];
        }).toList();
      }
      if (savedMeta is List) {
        _aiConversations = savedMeta
            .whereType<Map>()
            .map((c) => Map<String, dynamic>.from(c))
            .toList();
      }
    } catch (e) {
      _savedConversations = [];
      _aiConversations = [];
    }
  }

  void setCurrentAiConversation(
      List<Map<String, String>> messages, String title) {
    _aiCurrentMessages =
        List.from(messages.map((m) => Map<String, String>.from(m)));
    _aiCurrentTitle = title;
    notifyListeners();
  }

  void deleteAiConversation(int index) {
    if (index < _aiConversations.length) {
      _aiConversations.removeAt(index);
      if (index < _savedConversations.length) {
        _savedConversations.removeAt(index);
      }
      _settingsBox.put(s('aiConvData'), _savedConversations);
      _settingsBox.put(s('aiConvMeta'), _aiConversations);
      notifyListeners();
    }
  }

  void startNewAiConversation() {
    _aiCurrentMessages = [
      {
        'role': 'ai',
        'message':
            'Hey! Ask me about your tasks, habits, productivity, or anything you need help with.'
      },
    ];
    _aiCurrentTitle = 'New Conversation';
    notifyListeners();
  }

  void setAiCurrentTitle(String title) {
    _aiCurrentTitle = title;
    notifyListeners();
  }

  void addAiMessage(String role, String message) {
    _aiCurrentMessages.add({'role': role, 'message': message});
    notifyListeners();
  }

  // Failure Recovery
  String get recoveryMode {
    final streak = _currentUser?.currentStreak ?? 0;
    if (streak >= 7) return 'recovery';
    if (streak >= 3) return 'warning';
    return 'normal';
  }

  List<String> get comebackPlan {
    return [
      'Day 1: Complete one small habit you enjoy',
      'Day 2: Do a 10-minute task you have been avoiding',
      'Day 3: Review your week and plan next week',
    ];
  }

  // AI Do Less analysis
  String get doLessAdvice {
    final activeHabits = habits.where((h) => h.isActive).length;
    final completed = activeHabitsCompletedToday;
    final rate = activeHabits > 0 ? completed / activeHabits : 1.0;

    if (activeHabits > 10 && rate < 0.5) {
      return 'You have $activeHabits daily habits but only complete ${(rate * 100).toStringAsFixed(0)}%. Consider removing ${activeHabits - 6} habits and focusing on the remaining ones.';
    }
    if (pendingTasks.length > 15) {
      return 'You have ${pendingTasks.length} pending tasks. Focus on your top 5 priorities and postpone the rest.';
    }
    return '';
  }

  // Smart Streaks
  int get focusStreak => _settingsBox.get('focusStreak', defaultValue: 0);
  int get readingStreak => _settingsBox.get('readingStreak', defaultValue: 0);
  int get exerciseStreak => _settingsBox.get('exerciseStreak', defaultValue: 0);

  // Notifications
  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> get notifications => _notifications;

  void loadNotifications() {
    final data = _settingsBox.get('notifications', defaultValue: []);
    _notifications = List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
    _unreadNotificationCount =
        _notifications.where((n) => n['read'] == false).length;
  }

  void addNotification(String title, String body, {String type = 'info'}) {
    _notifications.insert(0, {
      'title': title,
      'body': body,
      'type': type,
      'read': false,
      'time': DateTime.now().toIso8601String()
    });
    _unreadNotificationCount =
        _notifications.where((n) => n['read'] == false).length;
    _settingsBox.put('notifications', _notifications);
    _settingsBox.put('unreadCount', _unreadNotificationCount);
    notifyListeners();
  }

  // Demo data
  bool get hasDemoData =>
      _settingsBox.get(s('hasDemoData'), defaultValue: false);

  void markDemoDataCreated() {
    _settingsBox.put(s('hasDemoData'), true);
  }

  // Cloud sync ---------------------------------------------------------------

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (_authed && !_isLoading && !_restoring) _schedulePush();
  }

  void _schedulePush() => _sync.schedulePush();

  Future<void> _initialCloudPull(String token) {
    return _sync.initialPull(
      token,
      localIsBlank: !hasDemoData || cloudRev == 0,
      restore: restoreFromSnapshot,
      onConflict: (remote, serverRev) {
        SyncService.conflict.value = {'data': remote, 'rev': serverRev};
      },
      onDone: _schedulePush,
    );
  }

  Future<void> restoreFromSnapshot(Map<dynamic, dynamic> snap) async {
    _restoring = true;
    try {
      final userMap = snap['user'];
      if (userMap is Map) {
        final restored = SyncService.userFromJson(userMap);
        if (restored != null) {
          _currentUser = restored;
          await _userBox.put('current', _currentUser!);
        }
      }

      final tasksRaw = snap['tasks'];
      if (tasksRaw is List) {
        final restoredTasks = <TaskModel>[];
        for (final t in tasksRaw) {
          if (t is Map) {
            final task = SyncService.taskFromJson(t);
            if (task != null) restoredTasks.add(task);
          }
        }
        await _taskBox.clear();
        for (final task in restoredTasks) {
          await _taskBox.add(task);
        }
        _tasks = restoredTasks;
      }

      final habitsRaw = snap['habits'];
      if (habitsRaw is List) {
        final restoredHabits = <HabitModel>[];
        for (final h in habitsRaw) {
          if (h is Map) {
            final habit = SyncService.habitFromJson(h);
            if (habit != null) restoredHabits.add(habit);
          }
        }
        await _habitBox.clear();
        for (final habit in restoredHabits) {
          await _habitBox.add(habit);
        }
        _habits = restoredHabits;
      }

      final rpgRaw = snap['rpg'];
      if (rpgRaw is Map) {
        await rpg.importState(Map<String, dynamic>.from(rpgRaw));
      }

      final settingsRaw = snap['settings'];
      if (settingsRaw is Map) {
        final sm = Map<String, dynamic>.from(settingsRaw);
        final themeName = sm['themeMode']?.toString();
        ThemeMode mode = ThemeMode.dark;
        if (themeName == 'light') {
          mode = ThemeMode.light;
        } else if (themeName == 'system') {
          mode = ThemeMode.system;
        }
        _themeMode = mode;
        final persisted = mode == ThemeMode.light
            ? 'light'
            : mode == ThemeMode.system
                ? 'system'
                : 'dark';
        await _settingsBox.put('themeMode', persisted);
        _currentUser?.theme = persisted;
        if (_currentUser != null) {
          await _userBox.put('current', _currentUser!);
        }
        final firstLaunch = sm['isFirstLaunch'];
        if (firstLaunch is bool) {
          _isFirstLaunch = firstLaunch;
          await _settingsBox.put('isFirstLaunch', firstLaunch);
        }
      }
    } finally {
      _restoring = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sync.cancelPending();
    super.dispose();
  }
}
