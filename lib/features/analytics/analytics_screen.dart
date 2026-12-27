import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../life_score/life_score_page.dart';

class _Eyebrow extends StatelessWidget {
  final String text;
  const _Eyebrow(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppType.micro(context));
  }
}

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: AppThemeColors.background(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppThemeColors.text(context)),
        ),
        title: Text(
          'Analytics',
          style: AppType.h2(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return SingleChildScrollView(
            padding: AppLayout.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Weekly XP headline
                const SizedBox(height: 4),
                Text('${_weekXpTotal(appState)}',
                    style: AppType.number(context, size: 44)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const _Eyebrow('XP This Week'),
                    const SizedBox(width: 10),
                    if (_weekXpDelta(appState) != 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _weekXpDelta(appState) > 0
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 12,
                            color: AppThemeColors.textTertiary(context),
                          ),
                          Text(
                            '${_weekXpDelta(appState).abs()} vs last week',
                            style: AppType.caption(context),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildWeeklyChart(context, appState)
                    .animate()
                    .fadeIn(delay: 200.ms),
                const SizedBox(height: 28),

                // Key Metrics (bento 2x2)
                const _Eyebrow('Key Metrics'),
                const SizedBox(height: 12),
                _buildInlineStats(context, appState)
                    .animate()
                    .fadeIn(delay: 300.ms),
                const SizedBox(height: 28),

                // XP share by attribute (this week)
                const _Eyebrow('XP By Attribute'),
                const SizedBox(height: 12),
                _buildAttrShare(context, appState)
                    .animate()
                    .fadeIn(delay: 350.ms),
                const SizedBox(height: 28),

                // Habit Consistency
                const _Eyebrow('Habit Consistency'),
                const SizedBox(height: 12),
                _buildHabitConsistency(context, appState)
                    .animate()
                    .fadeIn(delay: 400.ms),
                const SizedBox(height: 28),

                // Life Score
                _buildLifeScore(context, appState),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLifeScore(BuildContext context, AppState appState) {
    // Same formula as LifeScorePage.
    final user = appState.currentUser;
    final discipline =
        (appState.habitCompletionRate * 100).clamp(0, 100).toInt();
    final productivity = (appState.dailyProgress * 100).clamp(0, 100).toInt();
    final consistency =
        ((user?.currentStreak ?? 0) * 3.5).clamp(0, 100).toInt();
    final totalHabits = appState.habits.where((h) => h.isActive).length;
    final health = totalHabits > 0
        ? (appState.activeHabitsCompletedToday / totalHabits * 100)
            .clamp(0, 100)
            .toInt()
        : 50;
    final learning = (totalHabits * 8).clamp(0, 100).toInt();
    final recovery = ((user?.currentStreak ?? 0) > 3 ? 80 : 40);
    final score = ((discipline +
                productivity +
                consistency +
                health +
                learning +
                recovery) /
            6)
        .clamp(0, 100)
        .toInt();

    Color tierColor;
    String tier;
    if (score >= 80) {
      tierColor = AppColors.mintEmerald;
      tier = 'Excellent';
    } else if (score >= 60) {
      tierColor = AppColors.electricIndigo;
      tier = 'Good';
    } else if (score >= 40) {
      tierColor = AppColors.warning;
      tier = 'Fair';
    } else {
      tierColor = AppColors.danger;
      tier = 'Needs Work';
    }

    const eyebrow = _Eyebrow('Life Score');
    const gap = SizedBox(height: 12);
    final content = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            Navigator.push(context, SlideUpRoute(page: const LifeScorePage())),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Text('$score',
                  style: GoogleFonts.manrope(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: tierColor)),
              const SizedBox(width: 6),
              Text('/100',
                  style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tier,
                        softWrap: true,
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 2),
                    Text('Tap for detailed breakdown',
                        softWrap: true,
                        style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: AppThemeColors.textTertiary(context))),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppThemeColors.textTertiary(context)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [eyebrow, gap, content],
    );
  }

  List<int> _weekXp(AppState appState) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dayDates = List<DateTime>.generate(
        7, (i) => today.subtract(Duration(days: 6 - i)));
    final perDay = List<int>.filled(7, 0);

    for (final e in appState.rpg.xpEvents) {
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t == null) continue;
      for (var i = 0; i < 7; i++) {
        final d = dayDates[i];
        if (t.year == d.year && t.month == d.month && t.day == d.day) {
          perDay[i] += ((e['xp'] as num?)?.toInt() ?? 0);
          break;
        }
      }
    }
    return perDay;
  }

  int _weekXpTotal(AppState appState) =>
      _weekXp(appState).reduce((a, b) => a + b);

  /// XP earned in the seven days before this one, for the hero comparison.
  int _prevWeekXpTotal(AppState appState) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 13));
    final end = today.subtract(const Duration(days: 7));
    var sum = 0;
    for (final e in appState.rpg.xpEvents) {
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t == null) continue;
      final d = DateTime(t.year, t.month, t.day);
      if (!d.isBefore(start) && !d.isAfter(end)) {
        sum += (e['xp'] as num?)?.toInt() ?? 0;
      }
    }
    return sum;
  }

  int _weekXpDelta(AppState appState) =>
      _weekXpTotal(appState) - _prevWeekXpTotal(appState);

  Widget _buildWeeklyChart(BuildContext context, AppState appState) {
    final perDay = _weekXp(appState);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dayDates = List<DateTime>.generate(
        7, (i) => today.subtract(Duration(days: 6 - i)));

    final maxVal = perDay.reduce((a, b) => a > b ? a : b);
    final maxY = (((maxVal <= 0 ? 50 : maxVal) / 50).ceil() * 50).toDouble();
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt().clamp(0, 6);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      labels[dayDates[idx].weekday - 1],
                      style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(context)),
                    ),
                  );
                },
              ),
            ),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppThemeColors.border(context).withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          barGroups: List.generate(7, (index) {
            final v = perDay[index].toDouble();
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: v,
                  width: 14,
                  color: AppColors.electricIndigo,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStatCell(String label, String value, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: AppType.h1(context)),
          const SizedBox(height: 8),
          Text(label,
              style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.0,
                  color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }

  Widget _buildInlineStats(BuildContext context, AppState appState) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _buildStatCell(
                    'Total Tasks',
                    '${appState.currentUser?.totalTasksCompleted ?? 0}',
                    context)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCell(
                    'Total Habits',
                    '${appState.currentUser?.totalHabitsCompleted ?? 0}',
                    context)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildStatCell(
                    'Active Habits',
                    '${appState.habits.where((h) => h.isActive).length}',
                    context)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCell('Current Level',
                    '${appState.currentUser?.level ?? 1}', context)),
          ],
        ),
      ],
    );
  }

  /// Stacked share of this week's positive XP per attribute, from the same
  /// xpEvents the weekly chart uses. Read-only presentation.
  Widget _buildAttrShare(BuildContext context, AppState appState) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final since = today.subtract(const Duration(days: 6));
    final totals = <String, int>{};
    for (final e in appState.rpg.xpEvents) {
      final xp = (e['xp'] as num?)?.toInt() ?? 0;
      if (xp <= 0) continue;
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t == null || t.isBefore(since)) continue;
      final attr = (e['attr'] as String?)?.trim().toLowerCase() ?? '';
      if (attr.isEmpty) continue;
      totals[attr] = (totals[attr] ?? 0) + xp;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (s, e) => s + e.value);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppThemeColors.border(context), width: 1),
      ),
      child: entries.isEmpty
          ? Text('No XP earned this week yet.',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 13, color: AppThemeColors.textSecondary(context)))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Row(
                    children: [
                      for (final en in entries)
                        Expanded(
                          flex: en.value,
                          child: Container(
                            height: 14,
                            color: AppColors.getCategoryColor(en.key),
                          ),
                        ),
                      if (total == 0)
                        Expanded(
                            child: Container(
                                height: 14,
                                color: AppThemeColors.border(context))),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final en in entries)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppColors.getCategoryColor(en.key),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${en.key[0].toUpperCase()}${en.key.substring(1)} • ${en.value} XP',
                            style: GoogleFonts.manrope(
                                fontSize: 12.5,
                                color: AppThemeColors.textSecondary(context)),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildHabitConsistency(BuildContext context, AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: (appState.habitCompletionRate * 100),
                      color: AppColors.mintEmerald,
                      radius: 26,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      value: ((1 - appState.habitCompletionRate) * 100)
                          .clamp(0, 100)
                          .toDouble(),
                      color:
                          AppThemeColors.border(context).withValues(alpha: 0.5),
                      radius: 26,
                      showTitle: false,
                    ),
                  ],
                  sectionsSpace: 4,
                  centerSpaceRadius: 56,
                ),
              ),
              Text(
                '${(appState.habitCompletionRate * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.manrope(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildLegendItem(context, 'Completed', AppColors.mintEmerald),
            _buildLegendItem(context, 'Remaining',
                AppThemeColors.border(context).withValues(alpha: 0.5)),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.manrope(
                fontSize: 12, color: AppThemeColors.textSecondary(context))),
      ],
    );
  }
}
