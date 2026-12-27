/// Pure habit streak rules, extracted from AppState.toggleHabit so the
/// streak/freeze decisions can be unit-tested without Hive or widgets.

class HabitStreak {
  HabitStreak._();

  static DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Decides how a habit's streak advances on a completion day.
  ///
  /// [history] is the completion history including today.
  /// [previousStreak] is the streak as stored before today.
  /// [freezeCredits] is the number of streak freeze credits available.
  ///
  /// The streak continues when yesterday was completed, when the streak had
  /// just started, or when exactly one day was missed and a freeze credit
  /// is available. Two or more missed days break the streak.
  static ({bool continues, int freezeConsumed}) decide({
    required List<DateTime> history,
    required DateTime today,
    required int previousStreak,
    required int freezeCredits,
  }) {
    final todayOnly = dayOnly(today);
    final yesterday = todayOnly.subtract(const Duration(days: 1));
    final days = history.map(dayOnly).toSet().toList()..sort();
    if (days.isEmpty || !days.contains(todayOnly)) {
      return (continues: false, freezeConsumed: 0);
    }
    if (previousStreak <= 0 || days.contains(yesterday)) {
      return (continues: true, freezeConsumed: 0);
    }
    final priorDays = days.where((d) => d.isBefore(todayOnly)).toList();
    if (priorDays.isEmpty) {
      return (continues: false, freezeConsumed: 0);
    }
    final gap = todayOnly.difference(priorDays.last).inDays;
    if (gap > 2) {
      return (continues: false, freezeConsumed: 0);
    }
    if (gap == 2 && freezeCredits > 0) {
      return (continues: true, freezeConsumed: 1);
    }
    return (continues: false, freezeConsumed: 0);
  }
}
