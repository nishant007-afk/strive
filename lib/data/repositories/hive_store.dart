import 'package:hive/hive.dart';

import '../../core/data/strive_rpg.dart';
import '../models/habit_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

/// Owns the Hive boxes used by [AppState]: the device-global settings box
/// plus the per-account user/tasks/habits boxes. Extracted from AppState
/// so box lifecycle lives in one place; Hive type ids and box names are
/// unchanged, so existing on-device data opens exactly as before.
class HiveStore {
  Box<UserModel>? _userBox;
  Box<TaskModel>? _taskBox;
  Box<HabitModel>? _habitBox;
  Box? _settingsBox;

  Box<UserModel> get userBox => _userBox!;
  Box<TaskModel> get taskBox => _taskBox!;
  Box<HabitModel> get habitBox => _habitBox!;
  Box get settingsBox => _settingsBox!;

  /// Opens the device-global settings box (idempotent).
  Future<Box> openSettings() async {
    return _settingsBox ??= await Hive.openBox('settings');
  }

  /// Opens the per-account boxes for [uid] (unsuffixed when signed out)
  /// and initializes the RPG store for the same account.
  Future<void> openAccount(String? uid, StriveRpg rpg) async {
    String s(String base) => uid == null ? base : '${base}_$uid';
    _userBox = await Hive.openBox<UserModel>(s('user'));
    _taskBox = await Hive.openBox<TaskModel>(s('tasks'));
    _habitBox = await Hive.openBox<HabitModel>(s('habits'));
    await rpg.init(uid);
  }

  /// Closes the per-account boxes and the RPG store.
  Future<void> closeAccount(StriveRpg rpg) async {
    for (final box in <Box?>[_userBox, _taskBox, _habitBox]) {
      try {
        await box?.close();
      } catch (_) {}
    }
    await rpg.close();
  }
}
