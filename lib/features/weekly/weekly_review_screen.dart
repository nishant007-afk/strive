import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

const Color _accent = Color(0xFF145C8A);
const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class WeeklyReviewScreen extends StatelessWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text('Weekly Review',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final rpg = appState.rpg;
          final now = DateTime.now();
          final cutoff = now.subtract(const Duration(days: 7));

          final weekXp = rpg.weekXp();
          final prev = rpg.prevWeekXp();

          final questsDone = appState.tasks.where((t) {
            if (t.state != 'Completed' || t.completedAt == null) return false;
            return t.completedAt!.isAfter(cutoff);
          }).length;

          final programTitles =
              rpg.programs.map((p) => p['title'] as String? ?? '').toSet();
          final events = rpg.xpEvents;
          final weekEvents = events.where((e) {
            final t = DateTime.tryParse(e['t'] as String? ?? '');
            return t != null && t.isAfter(cutoff);
          }).toList();
          final missionsDone = weekEvents
              .where((e) => programTitles.contains(e['source']))
              .length;

          // Per attribute XP gained within 7 days.
          final weekAttrXp = <String, int>{};
          for (final e in weekEvents) {
            final key = e['attr'] as String? ?? '';
            weekAttrXp[key] = (weekAttrXp[key] ?? 0) + (e['xp'] as num).toInt();
          }
          String? topKey;
          var topVal = 0;
          weekAttrXp.forEach((key, value) {
            if (value > topVal) {
              topVal = value;
              topKey = key;
            }
          });
          String? topLabel;
          if (topKey != null) {
            topLabel = kAttributes
                .firstWhere((a) => a.key == topKey,
                    orElse: () => AttrMeta(topKey!, topKey!))
                .label;
          }

          final overdueCount =
              appState.pendingTasks.where((t) => t.isOverdue).length;
          final activeHabits =
              appState.habits.where((h) => h.isActive).length;
          final habitPct = (appState.habitCompletionRate * 100).round();

          bool examSoon() {
            final acad = rpg.academics;
            final exams = (acad['exams'] as List?) ?? [];
            for (final raw in exams) {
              final e = Map<String, dynamic>.from(raw as Map);
              final d = DateTime.tryParse((e['dateIso'] ?? '') as String);
              if (d == null) continue;
              final days = d.difference(now).inDays;
              if (days >= 0 && days <= 14) return true;
            }
            return false;
          }

          String? bestWeekday() {
            final monthAgo = now.subtract(const Duration(days: 30));
            const dayNames = [
              'Monday', 'Tuesday', 'Wednesday', 'Thursday',
              'Friday', 'Saturday', 'Sunday',
            ];
            final counts = List<int>.filled(7, 0);
            for (final e in events) {
              final t = DateTime.tryParse(e['t'] as String? ?? '');
              if (t == null || !t.isAfter(monthAgo)) continue;
              counts[t.weekday - 1]++;
            }
            var best = 0;
            for (var i = 1; i < 7; i++) {
              if (counts[i] > counts[best]) best = i;
            }
            if (counts[best] == 0) return null;
            return dayNames[best];
          }

          int? digitalSocialAvg() {
            var count = 0;
            var sum = 0;
            for (var i = 0; i < 30; i++) {
              final log = rpg.digitalLog(now.subtract(Duration(days: i)));
              if (log == null || log['social'] == null) continue;
              count++;
              sum += (log['social'] as num).toInt();
            }
            if (count < 3) return null;
            return (sum / count).round();
          }

          String? opportunity() {
            if (examSoon()) return 'Start Exam Preparation today.';
            final covered =
                rpg.programs.map((p) => p['area'] as String? ?? '').toSet();
            final active = rpg.attributeSummaries().where((s) {
              final key = s['key'] as String;
              return (s['xp'] as num?)?.toInt() != 0 &&
                  kAttributes.any((a) => a.key == key);
            }).toList()
              ..sort((a, b) => ((a['level'] as num?)?.toInt() ?? 0)
                  .compareTo((b['level'] as num?)?.toInt() ?? 0));
            for (final s in active) {
              final key = s['key'] as String;
              final meta = kAttributes.firstWhere((a) => a.key == key);
              if (!covered.contains(meta.label)) return 'Add a ${meta.label} program.';
            }
            if (overdueCount > 0) return 'Clear overdue quests first.';
            return null;
          }

          final wentWell = <String>[
            if (questsDone > 0) 'Closed $questsDone quests.',
            if (missionsDone > 0) 'Advanced $missionsDone program steps.',
            if (weekXp > prev && prev > 0) 'XP up versus last week.',
          ];
          final wentWrong = <String>[
            if (overdueCount > 0)
              '$overdueCount ${overdueCount == 1 ? 'quest' : 'quests'} overdue.',
            if (activeHabits > 0 && habitPct < 50)
              'Routine completion at $habitPct%.',
            if (examSoon() && (weekAttrXp['academics'] ?? 0) == 0)
              'Exam near, academics untouched.',
          ];
          final weekday = bestWeekday();
          final socialAvg = digitalSocialAvg();
          final patterns = <String>[
            if (weekday != null) 'Most active on $weekday.',
            if (socialAvg != null)
              'Social media averaged ${socialAvg}m daily.',
          ];
          final opp = opportunity();
          final nextFocus = topLabel != null
              ? 'Keep one quest going in $topLabel.'
              : 'Pick one quest tomorrow morning.';

          // Display-only: per-day XP for the last 7 days, oldest to today.
          final dayXp = List<int>.filled(7, 0);
          for (final e in events) {
            final t = DateTime.tryParse(e['t'] as String? ?? '');
            if (t == null) continue;
            final diff =
                DateTime(now.year, now.month, now.day)
                    .difference(DateTime(t.year, t.month, t.day))
                    .inDays;
            if (diff >= 0 && diff < 7) {
              dayXp[6 - diff] += (e['xp'] as num).toInt();
            }
          }
          final maxDayXp =
              dayXp.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 31);

          var sectionIndex = 1;
          String nextIdx() => (sectionIndex++).toString().padLeft(2, '0');

          Widget insightRow(int i, String text) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Text(i.toString(),
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _accent)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(text,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              height: 1.5,
                              color:
                                  AppThemeColors.textSecondary(context))),
                    ),
                  ],
                ),
              );

          Widget insightSection(List<String> items) => AppSurface(
                showShadow: true,
                borderRadius: 22,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0)
                        Divider(
                            height: 1,
                            thickness: 1,
                            color: AppThemeColors.border(context)),
                      insightRow(i + 1, items[i]),
                    ],
                  ],
                ),
              );

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              const SizedBox(height: 12),
              // Hero: total XP numeral + delta on an indigo card.
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(22),
                color: _accent,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('XP THIS WEEK',
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  color: Colors.white.withValues(alpha: 0.75))),
                          const SizedBox(height: 8),
                          Text('$weekXp',
                              style: GoogleFonts.poppins(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                  letterSpacing: -1.5,
                                  color: Colors.white)),
                          const SizedBox(height: 8),
                          if (prev > 0)
                            Text(
                              '${weekXp >= prev ? 'Up' : 'Down'} ${(((weekXp - prev) / prev) * 100).abs().round()}% from last week',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.88)),
                            )
                          else
                            Text('Your first tracked week. Baseline set.',
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.85))),
                          const SizedBox(height: 6),
                          Text('$questsDone quests \u00B7 $missionsDone missions',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.75))),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bolt_rounded,
                          size: 24, color: Colors.white),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppLayout.xl),

                      // Week rhythm block: 7 pill day bars on a white card.
                      AppSurface(
                        showShadow: true,
                        borderRadius: 24,
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var d = 0; d < 7; d++)
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: (8 +
                                              (dayXp[d] / maxDayXp * 64)
                                                  .round())
                                          .toDouble(),
                                      decoration: BoxDecoration(
                                        color: d == 6
                                            ? _accent
                                            : dayXp[d] == 0
                                                ? AppThemeColors.border(context)
                                                : _accent
                                                    .withValues(alpha: 0.35),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(_dayLetters[d],
                                        style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: d == 6
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: d == 6
                                                ? _accent
                                                : AppThemeColors.textTertiary(
                                                    context))),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 450.ms)
                          .slideY(begin: 0.1, end: 0),

              if (wentWell.isNotEmpty) ...[
                const SizedBox(height: AppLayout.xxl),
                _NumberedHead(nextIdx(), 'Went Well'),
                insightSection(wentWell),
              ],
              if (wentWrong.isNotEmpty) ...[
                const SizedBox(height: AppLayout.xxl),
                _NumberedHead(nextIdx(), 'Went Wrong'),
                insightSection(wentWrong),
              ],
              if (patterns.isNotEmpty) ...[
                const SizedBox(height: AppLayout.xxl),
                _NumberedHead(nextIdx(), 'Patterns'),
                insightSection(patterns),
              ],
              if (opp != null) ...[
                const SizedBox(height: AppLayout.xxl),
                _NumberedHead(nextIdx(), 'Biggest Opportunity'),
                insightSection([opp]),
              ],
              const SizedBox(height: AppLayout.xxl),
              _NumberedHead(nextIdx(), 'Next Focus'),
              insightSection([nextFocus]),
              const SizedBox(height: AppLayout.xl),
              Text(
                'Coach: one honest week teaches more than a perfect plan.',
                textAlign: TextAlign.center,
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.5,
                    color: AppThemeColors.textTertiary(context))),
              const SizedBox(height: AppLayout.xl),
            ],
          );
        },
      ),
    );
  }
}

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;

  const _NumberedHead(this.index, this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              index,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
