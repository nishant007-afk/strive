import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../../core/data/strive_rpg.dart';
import '../tasks/tasks_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/league_screen.dart';
import '../journey/journey_screen.dart';
import '../explore/explore_screen.dart';
import '../focus/focus_screen.dart';
import '../../core/utils/leagues.dart';
import '../../core/services/sync_service.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/daily_ring.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final Set<String> _doneQuestKeys = <String>{};
  bool _doneSeeded = false;

  void _seedDoneQuests(AppState appState) {
    if (_doneSeeded) return;
    _doneSeeded = true;
    final now = DateTime.now();
    for (final t in appState.tasks) {
      final c = t.completedAt;
      if (t.isCompleted &&
          c != null &&
          c.year == now.year &&
          c.month == now.month &&
          c.day == now.day) {
        _doneQuestKeys.add('task:${t.id}');
      }
    }
    for (final h in appState.habits) {
      if (h.isActive && h.isCompletedToday) {
        _doneQuestKeys.add('habit:${h.id}');
      }
    }
    for (final p in appState.rpg.activePrograms) {
      final last = p['lastCompletedDate']?.toString() ?? '';
      final d = DateTime.tryParse(last);
      if (d != null &&
          d.year == now.year &&
          d.month == now.month &&
          d.day == now.day) {
        _doneQuestKeys.add('mission:${p['id']}');
      }
    }
  }

  int _xpTodayToday(AppState appState) {
    final now = DateTime.now();
    var sum = 0;
    for (final e in appState.rpg.xpEvents) {
      final t = DateTime.tryParse(e['t']?.toString() ?? '');
      if (t != null &&
          t.year == now.year &&
          t.month == now.month &&
          t.day == now.day) {
        sum += (e['xp'] as num).toInt();
      }
    }
    return sum;
  }

  double _ringPct(int questsLeft) {
    final total = questsLeft + _doneQuestKeys.length;
    return (1 - questsLeft / (total > 0 ? total : 1)).clamp(0.0, 1.0);
  }

  String _firstName(AppState appState) {
    final user = appState.currentUser;
    final name = (user?.name ?? '').trim();
    if (name.isNotEmpty) return name.split(' ').first;
    return 'Champion';
  }

  Future<void> _completeQuest(AppState appState, Map<String, dynamic> quest) async {
    final kind = quest['kind'] as String? ?? 'task';
    final xp = (quest['xp'] as num).toInt();
    final preLevel = appState.currentUser?.level ?? 1;
    await appState.completeQuest(quest);
    if (!mounted) return;
    setState(() => _doneQuestKeys.add('$kind:${quest['id']}'));
    showXpOverlay(context, xp);
    final newLevel = appState.currentUser?.level ?? preLevel;
    if (newLevel > preLevel && newLevel > 1) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) showLevelUpOverlay(context, newLevel);
      });
    }
  }

  void _dismissNotice(String programId) {
    context.read<AppState>().rpg.consumeAdjustNotice(programId);
    setState(() {});
  }

  Future<void> _resolveConflict(AppState appState, bool keepMine) async {
    final conflict = SyncService.conflict.value;
    if (conflict == null) return;
    if (keepMine) {
      await SyncService.resolveKeepMine(appState);
    } else {
      final data = conflict['data'];
      if (data is Map) {
        await SyncService.resolvePullCloud(
            appState, Map<String, dynamic>.from(data));
      }
    }
    if (mounted) setState(() {});
  }

  Widget _conflictButton(
      BuildContext context, String label, bool filled, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? AppColors.warning : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: filled ? const Color(0xFF1A1A25) : AppColors.warning,
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    _seedDoneQuests(appState);
    final user = appState.currentUser;
    final level = user?.level ?? 1;
    final league = getCurrentLeague(level);
    final rpg = appState.rpg;

    Map<String, dynamic>? adjustProgram;
    Map<String, dynamic>? boostProgram;
    for (final p in rpg.activePrograms) {
      if (adjustProgram == null && p['adjustNotice'] == true) adjustProgram = p;
      if (boostProgram == null && p['boostNotice'] == true) boostProgram = p;
    }

    final quests = appState.todayQuests;
    final activePrograms = rpg.activePrograms.take(3).toList();
    final streak = user?.currentStreak ?? 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
            AppLayout.pageVertical, AppLayout.pageHorizontal, 104),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: Icon(Icons.menu_rounded,
                      color: AppThemeColors.text(context), size: 24),
                  padding: const EdgeInsets.all(12),
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    appState.markNotificationsRead();
                    Navigator.push(
                      context,
                      SlideUpRoute(page: const NotificationsScreen()),
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(Icons.notifications_outlined,
                        color: AppThemeColors.textSecondary(context), size: 24),
                  ),
                ),
              ],
            ),

            ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: SyncService.conflict,
              builder: (context, conflict, _) {
                if (conflict == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 4),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sync conflict',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.text(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your data differs from the cloud.',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _conflictButton(
                              context, 'Keep mine', true,
                              () => _resolveConflict(appState, true)),
                          const SizedBox(width: 8),
                          _conflictButton(
                              context, 'Use cloud', false,
                              () => _resolveConflict(appState, false)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            if (adjustProgram != null) ...[
              const SizedBox(height: 12),
              _NoticeRow(
                title: 'Plan adjusted',
                body: 'Load reduced to match your week.',
                onDismiss: () => _dismissNotice(adjustProgram!['id'] as String),
              ),
            ],
            if (boostProgram != null) ...[
              const SizedBox(height: 12),
              _NoticeRow(
                title: 'Pace increased',
                body: 'Difficulty raised.',
                onDismiss: () => _dismissNotice(boostProgram!['id'] as String),
              ),
            ],

            const SizedBox(height: AppLayout.md),
            _heroBlock(context, appState, level, league, quests.length),
            const SizedBox(height: AppLayout.md),
            _bentoStatsRow(context, streak, quests.length),

            const SizedBox(height: AppLayout.sectionGap),
            Text(
              'YOUR QUESTS',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppThemeColors.textTertiary(context),
              ),
            ).animate(delay: 160.ms).fadeIn(duration: 400.ms).slideY(
                  begin: 0.25,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOut,
                ),
            const SizedBox(height: 6),

            if (quests.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nothing scheduled. Good.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rest earns the next rep.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AppThemeColors.textTertiary(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.push(
                          context, SlideUpRoute(page: const TasksScreen())),
                      child: Text('Open quests',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ],
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: quests.length,
                separatorBuilder: (_, __) => const AppDivider(),
                itemBuilder: (context, index) => _QuestRow(
                  key: ValueKey('${quests[index]['kind']}:${quests[index]['id']}'),
                  quest: quests[index],
                  onComplete: () => _completeQuest(appState, quests[index]),
                ).animate(delay: (40.ms * index)).fadeIn(
                      duration: 320.ms,
                      curve: Curves.easeOut,
                    ).slideY(
                      begin: 0.12,
                      end: 0,
                      duration: 320.ms,
                      curve: Curves.easeOut,
                    ),
              ),

            if (quests.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.push(
                      context, SlideUpRoute(page: const TasksScreen())),
                  child: Text('All quests',
                      style: GoogleFonts.poppins(fontSize: 13)),
                ),
              ),

            const SizedBox(height: AppLayout.sectionGap),
            Text(
              'ACTIVE JOURNEY',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppThemeColors.textTertiary(context),
              ),
            ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(
                  begin: 0.25,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOut,
                ),
            const SizedBox(height: AppLayout.md),

            if (activePrograms.isEmpty)
              _journeyEmptyBlock(context)
            else ...[
              _journeyBlock(context, rpg, activePrograms.first),
              if (activePrograms.length > 1)
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.push(context,
                        SlideUpRoute(page: const JourneyScreen())),
                    child: Text('View all journeys',
                        style: GoogleFonts.poppins(fontSize: 13)),
                  ),
                ),
            ],

            const SizedBox(height: AppLayout.xl),
          ],
        ),
      ),
    );
  }

  Color _blockColor(BuildContext context) =>
      AppThemeColors.isDark(context)
          ? const Color(0xFF14141B)
          : AppThemeColors.card(context);

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _dateLine() {
    const weekdays = [
      'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN',
    ];
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final n = DateTime.now();
    return '${weekdays[n.weekday - 1]} ${n.day} ${months[n.month - 1]} ${n.year}';
  }

  Widget _heroBlock(BuildContext context, AppState appState, int level,
      League league, int questsLeft) {
    final user = appState.currentUser;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _blockColor(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_greeting()}, ${_firstName(appState)}',
            softWrap: true,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppThemeColors.textSecondary(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _dateLine(),
            softWrap: true,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.4,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.push(context,
                          SlideUpRoute(page: const LeagueScreen())),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shield_outlined,
                                size: 16, color: league.color),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                StriveRpg.rankLabel(level),
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                  color: league.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (user?.xpProgress ?? 0.0).clamp(0.0, 1.0),
                        backgroundColor: AppThemeColors.border(context),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${user?.currentXp ?? 0} / ${user?.xpForNextLevel ?? 1} XP TO LEVEL ${level + 1}',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: AppThemeColors.textTertiary(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '$level',
                softWrap: true,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.0,
                  color: AppThemeColors.text(context),
                ),
              ).animate(delay: 120.ms).fadeIn(duration: 500.ms).slideY(
                    begin: -0.25,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),
              const SizedBox(width: 14),
              DailyRing(
                pct: _ringPct(questsLeft),
                xpToday: _xpTodayToday(appState),
                size: 140,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(
          begin: 0.08,
          end: 0,
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _bentoStatsRow(BuildContext context, int streak, int questsLeft) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: _statBlock(
              context,
              label: streak > 0 ? 'DAY STREAK' : 'START A STREAK',
              value: '$streak',
              unit: streak > 0 ? 'DAYS' : null,
              coach: streak > 0
                  ? 'The chain holds. Do the work.'
                  : 'One completion starts it.',
              delayMs: 60,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: _statBlock(
              context,
              label: 'QUESTS LEFT',
              value: '$questsLeft',
              coach: questsLeft == 0
                  ? 'Nothing scheduled. Good.'
                  : 'Clear them, then rest.',
              delayMs: 120,
            ),
          ),
        ],
      ),
    ).animate(delay: 80.ms).fadeIn(duration: 420.ms).slideY(
          begin: 0.12,
          end: 0,
          duration: 420.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _statBlock(
    BuildContext context, {
    required String label,
    required String value,
    required String coach,
    String? unit,
    required int delayMs,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _blockColor(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            softWrap: true,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                softWrap: true,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.0,
                  color: AppThemeColors.text(context),
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Text(
                  unit,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            coach,
            softWrap: true,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              height: 1.35,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
        ],
      ),
    ).animate(delay: delayMs.ms).fadeIn(duration: 420.ms).slideY(
          begin: 0.12,
          end: 0,
          duration: 420.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _journeyEmptyBlock(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          Navigator.push(context, SlideUpRoute(page: const ExploreScreen())),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _blockColor(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NO ACTIVE JOURNEY',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick up where you left off. Start a program in Explore.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.4,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppThemeColors.textTertiary(context)),
          ],
        ),
      ),
    ).animate(delay: 260.ms).fadeIn(duration: 420.ms).slideY(
          begin: 0.12,
          end: 0,
          duration: 420.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _journeyBlock(
      BuildContext context, StriveRpg rpg, Map<String, dynamic> program) {
    final progress = rpg.programProgress(program).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final phase =
        progress < 0.34 ? 'Foundation' : (progress < 0.67 ? 'Build' : 'Master');
    final totalMissions = StriveRpg.missionsOf(program['id'] as String).length;
    final doneMissions = (program['doneMissionIdx'] as List).length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          Navigator.push(context, SlideUpRoute(page: const JourneyScreen())),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _blockColor(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    program['title'] as String? ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  softWrap: true,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppThemeColors.border(context),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  phase.toUpperCase(),
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
                const Spacer(),
                Text(
                  '$doneMissions/$totalMissions DONE',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate(delay: 280.ms).fadeIn(duration: 420.ms).slideY(
          begin: 0.12,
          end: 0,
          duration: 420.ms,
          curve: Curves.easeOut,
        );
  }

}

class _QuestRow extends StatefulWidget {
  final Map<String, dynamic> quest;
  final VoidCallback onComplete;

  const _QuestRow({super.key, required this.quest, required this.onComplete});

  @override
  State<_QuestRow> createState() => _QuestRowState();
}

class _QuestRowState extends State<_QuestRow> {
  static final RegExp _studyWords = RegExp(
      r'\b(study|homework|exam|assignment|chapter|revise)\b',
      caseSensitive: false);

  bool _celebrating = false;

  bool get _isMission => (widget.quest['kind'] as String? ?? 'task') == 'mission';

  void _handleCheck() {
    if (_celebrating) return;
    if (_isMission) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() => _celebrating = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _celebrating = false);
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final kind = quest['kind'] as String? ?? 'task';
    final subtitle = quest['subtitle'] as String?;
    final xp = (quest['xp'] as num).toInt();

    Color checkColor;
    switch (kind) {
      case 'mission':
        checkColor = AppColors.primary;
        break;
      case 'habit':
        checkColor = AppColors.success;
        break;
      default:
        checkColor = AppThemeColors.textTertiary(context);
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openSheet(context),
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleCheck,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: AnimatedScale(
                  scale: !_celebrating ? 1.0 : 1.15,
                  duration: Duration(milliseconds: _celebrating ? 120 : 130),
                  curve: Curves.easeOut,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: kind == 'habit'
                          ? AppColors.success.withValues(alpha: 0.15)
                          : Colors.transparent,
                      border: Border.all(color: checkColor, width: 1.5),
                    ),
                    child: Icon(Icons.check_rounded,
                        size: 16, color: checkColor.withValues(alpha: 0.55)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      quest['title'] as String? ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppThemeColors.text(context),
                          ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppThemeColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '+$xp',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: AppColors.accent),
            ),
          ],
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    final quest = widget.quest;
    final kind = quest['kind'] as String? ?? 'task';
    final title = quest['title'] as String? ?? '';
    final subtitle = quest['subtitle'] as String?;
    final xp = (quest['xp'] as num).toInt();
    final studyLike = _studyWords.hasMatch(title);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppThemeColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppThemeColors.border(sheetContext),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
                    AppLayout.lg, AppLayout.pageHorizontal, AppLayout.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(sheetContext),
                      ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(sheetContext),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '+$xp XP',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    Divider(
                      height: 24,
                      thickness: 0.5,
                      color: AppThemeColors.border(sheetContext),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          HapticFeedback.lightImpact();
                          widget.onComplete();
                        },
                        child: Text('Mark done',
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    if (kind == 'mission')
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.push(context,
                                SlideUpRoute(page: const JourneyScreen()));
                          },
                          child: Text('View program',
                              style: GoogleFonts.poppins(fontSize: 13)),
                        ),
                      ),
                    if (studyLike)
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.push(context,
                                SlideUpRoute(page: const FocusScreen()));
                          },
                          child: Text('Start Focus timer',
                              style: GoogleFonts.poppins(fontSize: 13)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NoticeRow extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback onDismiss;

  const _NoticeRow({
    required this.title,
    required this.body,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.tune_rounded, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$title \u00B7 $body',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded,
                size: 16, color: AppThemeColors.textTertiary(context)),
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

