import 'package:flutter_test/flutter_test.dart';
import 'package:strive/core/services/habit_streak.dart';

void main() {
  final today = DateTime(2026, 12, 15);
  DateTime daysAgo(int n) => today.subtract(Duration(days: n));

  group('HabitStreak.decide', () {
    test('new habit completes today and starts a streak', () {
      final r = HabitStreak.decide(
        history: [today],
        today: today,
        previousStreak: 0,
        freezeCredits: 0,
      );
      expect(r.continues, true);
      expect(r.freezeConsumed, 0);
    });

    test('consecutive day continues the streak without a freeze', () {
      final r = HabitStreak.decide(
        history: [today, daysAgo(1)],
        today: today,
        previousStreak: 1,
        freezeCredits: 0,
      );
      expect(r.continues, true);
      expect(r.freezeConsumed, 0);
    });

    test('one missed day continues the streak only with a freeze credit',
        () {
      final r = HabitStreak.decide(
        history: [today, daysAgo(2)],
        today: today,
        previousStreak: 1,
        freezeCredits: 1,
      );
      expect(r.continues, true);
      expect(r.freezeConsumed, 1);
    });

    test('one missed day breaks the streak without a freeze credit', () {
      final r = HabitStreak.decide(
        history: [today, daysAgo(2)],
        today: today,
        previousStreak: 1,
        freezeCredits: 0,
      );
      expect(r.continues, false);
      expect(r.freezeConsumed, 0);
    });

    test('two missed days break the streak even with a freeze credit', () {
      final r = HabitStreak.decide(
        history: [today, daysAgo(3)],
        today: today,
        previousStreak: 1,
        freezeCredits: 1,
      );
      expect(r.continues, false);
      expect(r.freezeConsumed, 0);
    });

    test('completion without today in history does not continue', () {
      final r = HabitStreak.decide(
        history: [daysAgo(1)],
        today: today,
        previousStreak: 1,
        freezeCredits: 1,
      );
      expect(r.continues, false);
      expect(r.freezeConsumed, 0);
    });
  });
}
