import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../../core/utils/leagues.dart';
import '../../core/services/sync_service.dart';
import '../../widgets/action_feedback.dart';
import '../tasks/tasks_screen.dart';
import '../notifications/notifications_screen.dart';
import '../journey/journey_screen.dart';
import '../explore/explore_screen.dart';
import 'widgets/today_header.dart';
import 'widgets/journey_section.dart';
import 'widgets/quest_row.dart';
import 'widgets/today_notice_row.dart';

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

  /// White circular icon button with a soft shadow (DailyFlutterUI style).
  Widget _circleButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        shape: BoxShape.circle,
        border: Border.all(color: AppThemeColors.border(context), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
                alpha: AppThemeColors.isDark(context) ? 0.2 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon,
            color: AppThemeColors.textSecondary(context), size: 21),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
            AppLayout.pageVertical, AppLayout.pageHorizontal, 104),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _circleButton(
                  context,
                  icon: Icons.menu_rounded,
                  onTap: () => Scaffold.of(context).openDrawer(),
                ),
                const Spacer(),
                _circleButton(
                  context,
                  icon: Icons.notifications_outlined,
                  onTap: () {
                    appState.markNotificationsRead();
                    Navigator.push(
                      context,
                      SlideUpRoute(page: const NotificationsScreen()),
                    );
                  },
                ),
              ],
            ),

            ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: SyncService.conflict,
              builder: (context, conflict, _) {
                if (conflict == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                        width: 1),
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
              TodayNoticeRow(
                title: 'Plan adjusted',
                body: 'Load reduced to match your week.',
                onDismiss: () => _dismissNotice(adjustProgram!['id'] as String),
              ),
            ],
            if (boostProgram != null) ...[
              const SizedBox(height: 12),
              TodayNoticeRow(
                title: 'Pace increased',
                body: 'Difficulty raised.',
                onDismiss: () => _dismissNotice(boostProgram!['id'] as String),
              ),
            ],

            const SizedBox(height: AppLayout.md),
            TodayHeader(
              appState: appState,
              league: league,
              questsLeft: quests.length,
              doneCount: _doneQuestKeys.length,
              xpToday: _xpTodayToday(appState),
            ),

            const SizedBox(height: AppLayout.sectionGap),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your quests',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                      context, SlideUpRoute(page: const TasksScreen())),
                  child: Text('See all',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ],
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
                separatorBuilder: (_, __) => const SizedBox.shrink(),
                itemBuilder: (context, index) => QuestRow(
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
                  child: Text('See all quests',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ),

            const SizedBox(height: AppLayout.sectionGap),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Active journey',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(context,
                      SlideUpRoute(page: const JourneyScreen())),
                  child: Text('See all',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ],
            ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(
                  begin: 0.25,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOut,
                ),
            const SizedBox(height: AppLayout.md),

            JourneySection(
              program: activePrograms.isEmpty ? null : activePrograms.first,
              rpg: rpg,
              onTap: () => Navigator.push(
                context,
                SlideUpRoute(
                  page: activePrograms.isEmpty
                      ? const ExploreScreen()
                      : const JourneyScreen(),
                ),
              ),
            ),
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

            const SizedBox(height: AppLayout.xl),
          ],
        ),
      ),
    );
  }

}
