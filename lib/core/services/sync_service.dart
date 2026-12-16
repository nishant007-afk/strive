import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../data/models/habit_model.dart';
import '../../data/models/task_model.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/app_state.dart';

class SyncService {
  static const String base = 'https://strive-db.nishantdahal18.workers.dev';

  static Future<Map<String, dynamic>?> pull(String token) async {
    try {
      final res = await http
          .get(
            Uri.parse('$base/state'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns the new revision reported by the server, or -1 on any failure.
  static Future<int> push(String token, String dataJson, int rev) async {
    try {
      final res = await http
          .put(
            Uri.parse('$base/state'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'data': dataJson, 'rev': rev}),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return -1;
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['rev'] is num) {
        return (decoded['rev'] as num).toInt();
      }
      return -1;
    } catch (_) {
      return -1;
    }
  }

  /// Permanently deletes the cloud account (snapshots + user row).
  /// Returns true when the server confirms with {ok:true}.
  static Future<bool> deleteAccount(String token) async {
    try {
      final res = await http
          .delete(
            Uri.parse('$base/auth/account'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return false;
      final decoded = jsonDecode(res.body);
      return decoded is Map && decoded['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  // ---- Sync conflict UX ----------------------------------------------------
  // Set by AppState when an initial pull finds both cloud and local data;
  // holds {'data': fullServerResponse, 'rev': serverRev}. UI listens and
  // resolves via resolveKeepMine/resolvePullCloud.

  static ValueNotifier<Map<String, dynamic>?> conflict = ValueNotifier(null);

  /// Overwrites the cloud with the current local snapshot at serverRev + 1.
  static Future<void> resolveKeepMine(AppState s) async {
    final c = conflict.value;
    conflict.value = null;
    final token = s.authToken;
    if (c == null || token == null) return;
    final serverRev = c['rev'] is num ? (c['rev'] as num).toInt() : s.cloudRev;
    final newRev =
        await push(token, jsonEncode(buildSnapshot(s)), serverRev + 1);
    if (newRev > 0) s.cloudRev = newRev;
  }

  /// Restores the conflicted cloud snapshot locally and adopts its revision.
  static Future<void> resolvePullCloud(AppState s, Map data) async {
    conflict.value = null;
    final payload = data['data'];
    if (payload is Map && payload.isNotEmpty) {
      await restoreSnapshot(s, Map<String, dynamic>.from(payload));
    }
    if (data['rev'] is num) {
      s.cloudRev = (data['rev'] as num).toInt();
    }
  }

  // ---- Snapshot assembly -------------------------------------------------

  static Map<String, dynamic> buildSnapshot(AppState s) {
    return {
      'user': s.currentUser == null
          ? <String, dynamic>{}
          : userToJson(s.currentUser!),
      'tasks': s.tasks.map(taskToJson).toList(),
      'habits': s.habits.map(habitToJson).toList(),
      'rpg': s.rpg.exportState(),
      'settings': {
        'themeMode': s.themeMode == ThemeMode.light
            ? 'light'
            : s.themeMode == ThemeMode.system
                ? 'system'
                : 'dark',
        'isFirstLaunch': s.isFirstLaunch,
      },
    };
  }

  static Future<void> restoreSnapshot(AppState s, Map snap) {
    return s.restoreFromSnapshot(snap);
  }

  // ---- Serializers (manual; models have no toJson/toMap) ------------------

  static Map<String, dynamic> userToJson(UserModel u) => {
        'name': u.name,
        'age': u.age,
        'occupation': u.occupation,
        'goals': List<String>.from(u.goals),
        'wakeUpTime': u.wakeUpTime,
        'sleepTime': u.sleepTime,
        'struggles': List<String>.from(u.struggles),
        'longTermGoals': List<String>.from(u.longTermGoals),
        'currentHabits': List<String>.from(u.currentHabits),
        'focusAreas': List<String>.from(u.focusAreas),
        'level': u.level,
        'totalXp': u.totalXp,
        'currentXp': u.currentXp,
        'coins': u.coins,
        'diamonds': u.diamonds,
        'currentStreak': u.currentStreak,
        'longestStreak': u.longestStreak,
        'badges': List<String>.from(u.badges),
        'achievements': List<String>.from(u.achievements),
        'avatarPath': u.avatarPath,
        'theme': u.theme,
        'createdAt': u.createdAt.toIso8601String(),
        'lastLoginDate': u.lastLoginDate?.toIso8601String(),
        'totalTasksCompleted': u.totalTasksCompleted,
        'totalHabitsCompleted': u.totalHabitsCompleted,
        'averageProductivity': u.averageProductivity,
        'title': u.title,
      };

  static Map<String, dynamic> taskToJson(TaskModel t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'priority': t.priority,
        'category': t.category,
        'difficulty': t.difficulty,
        'estimatedMinutes': t.estimatedMinutes,
        'deadline': t.deadline?.toIso8601String(),
        'isRecurring': t.isRecurring,
        'recurrencePattern': t.recurrencePattern,
        'reminderTime': t.reminderTime?.toIso8601String(),
        'subtasks': List<String>.from(t.subtasks),
        'labels': List<String>.from(t.labels),
        'state': t.state,
        'progress': t.progress,
        'createdAt': t.createdAt.toIso8601String(),
        'completedAt': t.completedAt?.toIso8601String(),
        'updatedAt': t.updatedAt.toIso8601String(),
        'colorTag': t.colorTag,
        'xpReward': t.xpReward,
      };

  static Map<String, dynamic> habitToJson(HabitModel h) => {
        'id': h.id,
        'name': h.name,
        'icon': h.icon,
        'color': h.color,
        'category': h.category,
        'frequency': h.frequency,
        'difficulty': h.difficulty,
        'xpReward': h.xpReward,
        'failurePenalty': h.failurePenalty,
        'currentStreak': h.currentStreak,
        'longestStreak': h.longestStreak,
        'completionHistory':
            h.completionHistory.map((d) => d.toIso8601String()).toList(),
        'reminderTimes': List<String>.from(h.reminderTimes),
        'createdAt': h.createdAt.toIso8601String(),
        'isActive': h.isActive,
        'totalCompletions': h.totalCompletions,
        'targetPerDay': h.targetPerDay,
        'todayCount': h.todayCount,
      };

  static UserModel? userFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    String str(String k, String fallback) {
      final v = m[k];
      return v is String && v.isNotEmpty ? v : fallback;
    }

    int intOf(String k, int fallback) {
      final v = m[k];
      return v is num ? v.toInt() : fallback;
    }

    List<String> strList(String k) {
      final v = m[k];
      return v is List ? v.map((e) => e.toString()).toList() : <String>[];
    }

    return UserModel(
      name: str('name', ''),
      age: intOf('age', 0),
      occupation: str('occupation', ''),
      goals: strList('goals'),
      wakeUpTime: str('wakeUpTime', '07:00'),
      sleepTime: str('sleepTime', '23:00'),
      struggles: strList('struggles'),
      longTermGoals: strList('longTermGoals'),
      currentHabits: strList('currentHabits'),
      focusAreas: strList('focusAreas'),
      level: intOf('level', 1),
      totalXp: intOf('totalXp', 0),
      currentXp: intOf('currentXp', 0),
      coins: intOf('coins', 0),
      diamonds: intOf('diamonds', 0),
      currentStreak: intOf('currentStreak', 0),
      longestStreak: intOf('longestStreak', 0),
      badges: strList('badges'),
      achievements: strList('achievements'),
      avatarPath: m['avatarPath'] is String ? m['avatarPath'] as String : null,
      theme: str('theme', 'dark'),
      createdAt:
          DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
      lastLoginDate: DateTime.tryParse(m['lastLoginDate']?.toString() ?? ''),
      totalTasksCompleted: intOf('totalTasksCompleted', 0),
      totalHabitsCompleted: intOf('totalHabitsCompleted', 0),
      averageProductivity: m['averageProductivity'] is num
          ? (m['averageProductivity'] as num).toDouble()
          : 0.0,
      title: str('title', 'Beginner'),
    );
  }

  static TaskModel? taskFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final title = m['title'];
    if (id is! String || title is! String) return null;
    DateTime? date(String k) => DateTime.tryParse(m[k]?.toString() ?? '');
    List<String> strList(String k, List<String> fallback) {
      final v = m[k];
      return v is List ? v.map((e) => e.toString()).toList() : fallback;
    }

    return TaskModel(
      id: id,
      title: title,
      description:
          m['description'] is String ? m['description'] as String : '',
      priority: m['priority'] is String ? m['priority'] as String : 'Medium',
      category: m['category'] is String ? m['category'] as String : 'Custom',
      difficulty:
          m['difficulty'] is String ? m['difficulty'] as String : 'Medium',
      estimatedMinutes: m['estimatedMinutes'] is num
          ? (m['estimatedMinutes'] as num).toInt()
          : 30,
      deadline: date('deadline'),
      isRecurring: m['isRecurring'] == true,
      recurrencePattern: m['recurrencePattern'] is String
          ? m['recurrencePattern'] as String
          : 'daily',
      reminderTime: date('reminderTime'),
      subtasks: strList('subtasks', <String>[]),
      labels: strList('labels', <String>[]),
      state: m['state'] is String ? m['state'] as String : 'Not Started',
      progress:
          m['progress'] is num ? (m['progress'] as num).toDouble() : 0.0,
      createdAt: date('createdAt') ?? DateTime.now(),
      completedAt: date('completedAt'),
      updatedAt: date('updatedAt') ?? DateTime.now(),
      colorTag: m['colorTag'] is String ? m['colorTag'] as String : null,
      xpReward: m['xpReward'] is num ? (m['xpReward'] as num).toInt() : 20,
    );
  }

  static HabitModel? habitFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final name = m['name'];
    if (id is! String || name is! String) return null;
    final historyRaw = m['completionHistory'];
    final completionHistory = <DateTime>[];
    if (historyRaw is List) {
      for (final e in historyRaw) {
        final d = DateTime.tryParse(e?.toString() ?? '');
        if (d != null) completionHistory.add(d);
      }
    }
    List<String> strList(String k, List<String> fallback) {
      final v = m[k];
      return v is List ? v.map((e) => e.toString()).toList() : fallback;
    }

    return HabitModel(
      id: id,
      name: name,
      icon: m['icon'] is String ? m['icon'] as String : '',
      color: m['color'] is String ? m['color'] as String : '#145C8A',
      category: m['category'] is String ? m['category'] as String : 'Custom',
      frequency: m['frequency'] is String ? m['frequency'] as String : 'Daily',
      difficulty:
          m['difficulty'] is String ? m['difficulty'] as String : 'Medium',
      xpReward: m['xpReward'] is num ? (m['xpReward'] as num).toInt() : 20,
      failurePenalty:
          m['failurePenalty'] is num ? (m['failurePenalty'] as num).toInt() : 5,
      currentStreak:
          m['currentStreak'] is num ? (m['currentStreak'] as num).toInt() : 0,
      longestStreak:
          m['longestStreak'] is num ? (m['longestStreak'] as num).toInt() : 0,
      completionHistory: completionHistory,
      reminderTimes: strList('reminderTimes', <String>[]),
      createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isActive: m['isActive'] is bool ? m['isActive'] as bool : true,
      totalCompletions: m['totalCompletions'] is num
          ? (m['totalCompletions'] as num).toInt()
          : 0,
      targetPerDay:
          m['targetPerDay'] is num ? (m['targetPerDay'] as num).toInt() : 1,
      todayCount:
          m['todayCount'] is num ? (m['todayCount'] as num).toInt() : 0,
    );
  }
}
