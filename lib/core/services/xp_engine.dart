import '../../data/models/user_model.dart';
import '../constants/app_constants.dart';

/// Pure XP/level/streak math, extracted from AppState/UserModel so the
/// rules can be unit-tested without Hive or widgets.
///
/// Formulas are intentionally identical to the existing ones:
/// XP needed to leave `level` is `AppConstants.xpForLevel(level)`
/// (50 * level * (level + 1)); [applyToUser] mirrors `UserModel.addXp`.
class XpEngine {
  XpEngine._();

  /// XP required to advance from [level] to the next level.
  static int xpForLevel(int level) => AppConstants.xpForLevel(level);

  /// Progress (0..1) through the current level.
  static double progress(int level, int currentXp) {
    final required = xpForLevel(level);
    if (required <= 0) return 0;
    return (currentXp / required).clamp(0.0, 1.0);
  }

  /// Pure XP application: adds [amount], then levels up while the
  /// current-level XP meets that level's requirement.
  static ({int level, int currentXp, int totalXp}) applyXp({
    required int level,
    required int currentXp,
    required int totalXp,
    required int amount,
  }) {
    var lvl = level;
    var cur = currentXp + amount;
    final tot = totalXp + amount;
    while (cur >= xpForLevel(lvl)) {
      cur -= xpForLevel(lvl);
      lvl++;
    }
    return (level: lvl, currentXp: cur, totalXp: tot);
  }

  /// Applies [amount] to [user] in place (same result as `user.addXp`).
  static void applyToUser(UserModel user, int amount) {
    final r = applyXp(
      level: user.level,
      currentXp: user.currentXp,
      totalXp: user.totalXp,
      amount: amount,
    );
    user.level = r.level;
    user.currentXp = r.currentXp;
    user.totalXp = r.totalXp;
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Computes (current, longest) day streaks from a completion [history].
  ///
  /// Current streak counts consecutive days ending today (or yesterday,
  /// so a streak stays alive until a full day is missed). Longest is the
  /// longest consecutive run anywhere in the history.
  static ({int current, int longest}) computeStreaks(
    List<DateTime> history,
    DateTime today,
  ) {
    final days = history.map(_dayOnly).toSet();
    if (days.isEmpty) return (current: 0, longest: 0);

    final sorted = days.toList()..sort();
    var longest = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }

    final todayOnly = _dayOnly(today);
    DateTime? anchor;
    if (days.contains(todayOnly)) {
      anchor = todayOnly;
    } else if (days.contains(todayOnly.subtract(const Duration(days: 1)))) {
      anchor = todayOnly.subtract(const Duration(days: 1));
    }
    var current = 0;
    if (anchor != null) {
      var day = anchor;
      while (days.contains(day)) {
        current++;
        day = day.subtract(const Duration(days: 1));
      }
    }
    return (current: current, longest: longest);
  }
}
