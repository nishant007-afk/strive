import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/strive_rpg.dart';
import '../../../core/services/xp_engine.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../core/utils/leagues.dart';
import '../../../data/providers/app_state.dart';
import '../../../widgets/daily_ring.dart';
import '../../profile/league_screen.dart';
import '../../../core/navigation/route_transitions.dart';

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String _dateLine() {
  const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  final n = DateTime.now();
  return '${weekdays[n.weekday - 1]} ${n.day} ${months[n.month - 1]} ${n.year}';
}

String _firstName(AppState appState) {
  final name = (appState.currentUser?.name ?? '').trim();
  if (name.isNotEmpty) return name.split(' ').first;
  return 'Champion';
}

/// Compact daily progress header: daily ring, streak, and XP progress
/// in one flat surface, so today's quests start immediately below it.
/// [doneCount] is how many of today's quests are already complete
/// (used only to size the ring percentage).
class TodayHeader extends StatelessWidget {
  final AppState appState;
  final League league;
  final int questsLeft;
  final int doneCount;
  final int xpToday;

  const TodayHeader({
    super.key,
    required this.appState,
    required this.league,
    required this.questsLeft,
    required this.doneCount,
    required this.xpToday,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final level = user?.level ?? 1;
    final streak = user?.currentStreak ?? 0;
    final total = questsLeft + doneCount;
    final ringPct =
        (1 - questsLeft / (total > 0 ? total : 1)).clamp(0.0, 1.0);

    return AppSurface(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DailyRing(
            pct: ringPct,
            xpToday: xpToday,
            size: 92,
            showGlow: false,
          ),
          const SizedBox(width: 16),
          Expanded(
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
                const SizedBox(height: 10),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.push(context,
                      SlideUpRoute(page: const LeagueScreen())),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 15, color: league.color),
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
                    value: XpEngine.progress(
                        level, user?.currentXp ?? 0),
                    backgroundColor: AppThemeColors.border(context),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${user?.currentXp ?? 0} / ${XpEngine.xpForLevel(level)} XP TO LEVEL ${level + 1}',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        size: 16, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      streak > 0
                          ? '$streak day streak'
                          : 'Start a streak today',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
}
