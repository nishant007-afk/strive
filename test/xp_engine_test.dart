import 'package:flutter_test/flutter_test.dart';
import 'package:strive/core/services/xp_engine.dart';
import 'package:strive/data/models/user_model.dart';

void main() {
  group('XpEngine level math', () {
    test('xpForLevel matches the level curve', () {
      expect(XpEngine.xpForLevel(1), 100);
      expect(XpEngine.xpForLevel(2), 300);
      expect(XpEngine.xpForLevel(3), 600);
    });

    test('progress is currentXp over requirement, clamped', () {
      expect(XpEngine.progress(1, 0), 0);
      expect(XpEngine.progress(1, 50), 0.5);
      expect(XpEngine.progress(1, 100), 1);
      expect(XpEngine.progress(2, 150), 0.5);
    });

    test('applyXp levels up across thresholds', () {
      final r = XpEngine.applyXp(level: 1, currentXp: 90, totalXp: 90, amount: 30);
      expect(r.level, 2);
      expect(r.currentXp, 20);
      expect(r.totalXp, 120);
    });

    test('applyXp can level up multiple times', () {
      // Level 1 needs 100, level 2 needs 300.
      final r = XpEngine.applyXp(level: 1, currentXp: 0, totalXp: 0, amount: 450);
      expect(r.level, 3);
      expect(r.currentXp, 50);
      expect(r.totalXp, 450);
    });

    test('applyToUser mirrors UserModel.addXp', () {
      final viaEngine = UserModel()..level = 1;
      final viaModel = UserModel()..level = 1;
      XpEngine.applyToUser(viaEngine, 250);
      viaModel.addXp(250);
      expect(viaEngine.level, viaModel.level);
      expect(viaEngine.currentXp, viaModel.currentXp);
      expect(viaEngine.totalXp, viaModel.totalXp);
    });
  });

  group('XpEngine streaks', () {
    final today = DateTime(2026, 12, 15);
    DateTime daysAgo(int n) => today.subtract(Duration(days: n));

    test('empty history has no streaks', () {
      final s = XpEngine.computeStreaks([], today);
      expect(s.current, 0);
      expect(s.longest, 0);
    });

    test('consecutive days ending today count as current streak', () {
      final s = XpEngine.computeStreaks(
        [today, daysAgo(1), daysAgo(2)],
        today,
      );
      expect(s.current, 3);
      expect(s.longest, 3);
    });

    test('streak stays alive when latest completion was yesterday', () {
      final s = XpEngine.computeStreaks([daysAgo(1), daysAgo(2)], today);
      expect(s.current, 2);
      expect(s.longest, 2);
    });

    test('streak breaks after a missed day', () {
      final s = XpEngine.computeStreaks([daysAgo(3), daysAgo(4)], today);
      expect(s.current, 0);
      expect(s.longest, 2);
    });

    test('longest run survives a later gap', () {
      final s = XpEngine.computeStreaks(
        [daysAgo(10), daysAgo(9), daysAgo(8), daysAgo(1), today],
        today,
      );
      expect(s.current, 2);
      expect(s.longest, 3);
    });

    test('duplicate completions on one day count once', () {
      final s = XpEngine.computeStreaks(
        [today, today, daysAgo(1)],
        today,
      );
      expect(s.current, 2);
      expect(s.longest, 2);
    });
  });
}
