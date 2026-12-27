import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/data/strive_rpg.dart';
import '../../../core/services/xp_engine.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../data/providers/app_state.dart';
import '../../../widgets/daily_ring.dart';
import '../../profile/league_screen.dart';
import '../../focus/focus_screen.dart';
import '../../calendar/calendar_screen.dart';
import '../../../core/navigation/route_transitions.dart';

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String _dateLine() {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final n = DateTime.now();
  return '${weekdays[n.weekday - 1]} ${n.day} ${months[n.month - 1]}';
}

/// Flat Today header: a compact top bar, then the daily ring as the visual
/// anchor beside the greeting, rank and streak, with the XP rail underneath.
class TodayHeader extends StatelessWidget {
  final AppState appState;
  final int questsLeft;
  final int doneCount;
  final int xpToday;
  final VoidCallback? onNotifications;

  const TodayHeader({
    super.key,
    required this.appState,
    required this.questsLeft,
    required this.doneCount,
    required this.xpToday,
    this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final level = user?.level ?? 1;
    final streak = user?.currentStreak ?? 0;
    final total = questsLeft + doneCount;
    final ringPct = (1 - questsLeft / (total > 0 ? total : 1)).clamp(0.0, 1.0);
    final xpProgress = XpEngine.progress(level, user?.currentXp ?? 0);
    final firstName = (user?.name ?? '').trim().split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const CalendarScreen())),
                child: Text(_dateLine(), style: AppType.caption(context)),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.push(
                  context, SlideUpRoute(page: const FocusScreen())),
              tooltip: 'Focus timer',
              icon: const Icon(Icons.timer_outlined, size: 22),
              color: AppThemeColors.textSecondary(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
            IconButton(
              onPressed: onNotifications,
              icon: const Icon(Icons.notifications_outlined, size: 22),
              color: AppThemeColors.textSecondary(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    firstName.isEmpty
                        ? _greeting()
                        : ', ',
                    style: AppType.h1(context).copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.push(context,
                            SlideUpRoute(page: const LeagueScreen())),
                        child: Text(
                          StriveRpg.rankLabel(level),
                          style: AppType.bodySmall(context).copyWith(
                            color: AppThemeColors.textSecondary(context),
                          ),
                        ),
                      ),
                      if (streak > 0)
                        Text(
                          ' day streak',
                          style: AppType.bodySmall(context).copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            DailyRing(
              pct: ringPct,
              xpToday: xpToday,
              size: 104,
              showGlow: false,
              centerText: total > 0 ? '/' : '0',
              centerLabel: total > 0 ? 'done' : '',
            ),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: xpProgress,
            backgroundColor: AppThemeColors.border(context),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Level  · / XP',
          style: AppType.caption(context),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(
          begin: 0.08,
          end: 0,
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }
}
