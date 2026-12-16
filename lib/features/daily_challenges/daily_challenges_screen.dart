import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';
import '../../core/data/strive_rpg.dart';

const Color _accent = Color(0xFF145C8A);

class DailyChallengesScreen extends StatefulWidget {
  const DailyChallengesScreen({super.key});

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen> {
  /// When the main challenge is sourced from an active program's current
  /// mission, this holds that program id so completion credits the mission.
  String? _mainSourceProgramId;

  int _xpOf(String reward) =>
      int.tryParse(reward.replaceAll(RegExp('[^0-9]'), '')) ?? 0;

  String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Last 7 days as dots, filled when challenges were claimed that day.
  /// Read-only: derived from the same challengeLog day keys as the streak.
  Widget _weekDots(AppState appState) {
    final days = <String>{};
    appState.rpg.challengeLog.forEach((_, entry) {
      if (entry is Map && entry['id'] is String) {
        days.add(entry['id'] as String);
      }
    });
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Builder(
      builder: (context) => Row(
        children: [
          for (var i = 6; i >= 0; i--) ...[
            if (i < 6) const SizedBox(width: 8),
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: days.contains(_dayKey(today.subtract(Duration(days: i))))
                    ? AppColors.warning
                    : AppThemeColors.border(context),
                border: i == 0
                    ? Border.all(
                        color: AppColors.warning.withValues(alpha: 0.55),
                        width: 1.5)
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _challengeStreak(AppState appState) {
    final days = <String>{};
    appState.rpg.challengeLog.forEach((_, entry) {
      if (entry is Map && entry['id'] is String) days.add(entry['id'] as String);
    });
    var cursor = DateTime.now();
    if (!days.contains(_dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(_dayKey(cursor))) return 0;
    }
    var streak = 0;
    while (days.contains(_dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  String _attrTag(AppState appState, String title) =>
      appState.attrForKeyword(title).toUpperCase();

  Future<void> _claim(AppState appState, String id, String reward) async {
    final rpg = appState.rpg;
    if (rpg.challengeDoneToday(id)) return;
    await appState.addChallengeReward(_xpOf(reward), appState.attrForKeyword(id));
    await rpg.setChallengeDone(id);
    if (mounted) setState(() {});
  }

  /// Main-card completion. When the card is mission-sourced
  /// (_mainSourceProgramId set) the tap credits the program mission via
  /// completeMissionQuest instead of the generic reward; otherwise it falls
  /// back to the plain challenge payout. Either way the daily log is marked.
  Future<void> _claimMain(
      AppState appState, String id, String reward) async {
    final rpg = appState.rpg;
    if (rpg.challengeDoneToday(id)) return;
    final programId = _mainSourceProgramId;
    if (programId != null) {
      await appState.completeMissionQuest(programId);
    } else {
      await appState.addChallengeReward(_xpOf(reward), appState.attrForKeyword(id));
    }
    await rpg.setChallengeDone(id);
    if (mounted) setState(() {});
  }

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
        title: Text("Today's Challenge",
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final challenges = _generateChallenges(appState);

          // Program priority: with an active program, the main challenge is
          // that program's current mission (first program wins). Fallback to
          // the generated challenge when there are no active programs.
          final rpg = appState.rpg;
          Map<String, dynamic>? mainMission;
          String? programTitle;
          final activePrograms = rpg.activePrograms;
          if (activePrograms.isNotEmpty) {
            final p = activePrograms.first;
            final mi = rpg.currentMissionIndex(p);
            if (mi >= 0) {
              final missions =
                  StriveRpg.missionsOf(p['id'] as String);
              if (mi < missions.length) {
                mainMission = missions[mi];
                programTitle = p['title'] as String;
                _mainSourceProgramId = p['id'] as String;
              }
            }
          }
          if (mainMission == null) _mainSourceProgramId = null;

          final mainTitle = mainMission != null
              ? mainMission['title'] as String
              : challenges[0]["title"]!;
          final mainSubtitle = mainMission != null
              ? 'From $programTitle'
              : challenges[0]["description"]!;
          final mainReward = mainMission != null
              ? '+${(mainMission['xp'] as num).toInt()} XP'
              : challenges[0]["reward"]!;
          final mainId = _mainSourceProgramId ?? challenges[0]["title"]!;
          final mainDone = appState.rpg.challengeDoneToday(mainId);
          final streak = _challengeStreak(appState);
          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_fire_department_rounded,
                        size: 21, color: AppColors.warning),
                  ),
                  const SizedBox(width: 12),
                  Text('$streak',
                      softWrap: false,
                      style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          color:
                              streak > 0 ? _accent : AppThemeColors.textTertiary(context))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'day challenge streak',
                      softWrap: true,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppThemeColors.textSecondary(context)),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 12),
              _weekDots(appState).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: AppLayout.lg),

              // Main challenge: full-width statement card.
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: mainDone ? null : () => _claimMain(appState, mainId, mainReward),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_attrTag(appState, mainTitle).toUpperCase(),
                              softWrap: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                  color: Colors.white.withValues(alpha: 0.72))),
                          const Spacer(),
                          Text('${_xpOf(mainReward)}',
                              softWrap: false,
                              style: GoogleFonts.poppins(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                  letterSpacing: -1,
                                  color: Colors.white)),
                          const SizedBox(width: 4),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('XP',
                                softWrap: false,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                    color: Colors.white.withValues(alpha: 0.72))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(mainTitle,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.25,
                              color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(mainSubtitle,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.82),
                              height: 1.45)),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: mainDone
                                  ? AppColors.success
                                  : Colors.transparent,
                              border: Border.all(
                                color: mainDone
                                    ? AppColors.success
                                    : Colors.white.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(Icons.check_rounded,
                                size: 30,
                                color: mainDone
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.55)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              mainDone
                                  ? 'Logged. Same time tomorrow.'
                                  : 'Tap to complete and claim XP.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                  color: Colors.white.withValues(alpha: 0.88)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xxl),
              const _NumberedHead('01', 'More Challenges'),
              ..._buildMoreChallenges(
                  context, appState, challenges.skip(1).toList()),
              const SizedBox(height: AppLayout.xl),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildMoreChallenges(
      BuildContext context, AppState appState, List<Map<String, String>> challenges) {
    final widgets = <Widget>[];
    for (int i = 0; i < challenges.length; i++) {
      final ch = challenges[i];
      final done = appState.rpg.challengeDoneToday(ch['title']!);
      final row = InkWell(
          onTap: done ? null : () => _claim(appState, ch['title']!, ch['reward']!),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppThemeColors.border(context), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                      alpha: AppThemeColors.isDark(context) ? 0.22 : 0.045),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.success.withValues(alpha: 0.12)
                            : _accent.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Text('${i + 1}',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: done ? AppColors.success : _accent)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(ch['title']!,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: done
                                      ? AppThemeColors.textTertiary(context)
                                      : AppThemeColors.text(context))),
                          const SizedBox(height: 4),
                          Text(ch['description']!,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color:
                                      AppThemeColors.textSecondary(context),
                                  height: 1.4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('+${_xpOf(ch['reward']!)}',
                            softWrap: false,
                            style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1,
                                color: done
                                    ? AppColors.success
                                    : AppThemeColors.text(context))),
                        const SizedBox(height: 3),
                        Text(done ? 'DONE' : 'XP',
                            softWrap: false,
                            style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: done
                                    ? AppColors.success
                                    : AppThemeColors
                                        .textTertiary(context))),
                      ],
                    ),
                  ],
                ),
          ),
        );
      widgets.add(
        row
            .animate()
            .fadeIn(duration: (500 + i * 60).ms)
            .slideY(begin: 0.1, end: 0),
      );
    }
    return widgets;
  }

  List<Map<String, String>> _generateChallenges(AppState appState) {
    final challenges = <Map<String, String>>[];
    final pendingTasks = appState.pendingTasks;
    final habitsDone = appState.activeHabitsCompletedToday;
    final totalHabits = appState.habits.where((h) => h.isActive).length;
    final completionRate = totalHabits > 0 ? habitsDone / totalHabits : 0.0;

    if (pendingTasks.isNotEmpty) {
      challenges.add({
        'title': 'Complete Your Top Task',
        'description': 'Finish the most important pending task: ${pendingTasks.first.title}',
        'reward': '+50 XP',
      });
    } else {
      challenges.add({
        'title': 'Add a New Challenge',
        'description': 'You have no pending tasks. Create something meaningful to work on.',
        'reward': '+20 XP',
      });
    }

    if (completionRate < 0.5 && totalHabits > 0) {
      challenges.add({
        'title': 'Habit Recovery',
        'description': 'Complete one habit you have been skipping. Consistency beats intensity.',
        'reward': '+30 XP',
      });
    }

    challenges.add({
      'title': 'Reflect Today',
      'description': 'Write down one thing you learned today and tell a friend.',
      'reward': '+20 XP',
    });

    challenges.add({
      'title': 'Move Your Body',
      'description': 'Do 10 minutes of physical activity. Walk, stretch, or exercise.',
      'reward': '+25 XP',
    });

    return challenges;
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
