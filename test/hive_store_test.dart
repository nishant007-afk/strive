import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:strive/core/data/strive_rpg.dart';
import 'package:strive/data/models/habit_model.dart';
import 'package:strive/data/models/task_model.dart';
import 'package:strive/data/models/user_model.dart';
import 'package:strive/data/repositories/hive_store.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('strive_hive_store_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(HabitModelAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('settings box opens and persists values', () async {
    final store = HiveStore();
    final box = await store.openSettings();
    await box.put('themeMode', 'dark');
    expect(box.get('themeMode'), 'dark');
    // Reopening returns the same live box.
    expect(await store.openSettings(), same(box));
  });

  test('account boxes round-trip tasks for a uid', () async {
    final store = HiveStore();
    final rpg = StriveRpg();
    await store.openAccount('test-uid', rpg);

    await store.taskBox.add(TaskModel(id: 't1', title: 'Round trip'));
    await store.userBox.put('current', UserModel(name: 'Test'));

    expect(store.taskBox.values.single.title, 'Round trip');
    expect(store.userBox.get('current')?.name, 'Test');

    await store.closeAccount(rpg);

    // Reopening the same uid sees the persisted data.
    final reopened = HiveStore();
    await reopened.openAccount('test-uid', StriveRpg());
    expect(reopened.taskBox.values.single.id, 't1');
    await reopened.closeAccount(StriveRpg());
  });

  test('different uids are isolated', () async {
    final a = HiveStore();
    await a.openAccount('uid-a', StriveRpg());
    await a.taskBox.add(TaskModel(id: 'only-a', title: 'A only'));
    await a.closeAccount(StriveRpg());

    final b = HiveStore();
    await b.openAccount('uid-b', StriveRpg());
    expect(b.taskBox.values, isEmpty);
    await b.closeAccount(StriveRpg());
  });
}
