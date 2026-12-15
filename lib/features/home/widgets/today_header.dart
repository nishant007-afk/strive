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

/// Daily progress header in the DailyFlutterUI style: one white,
/// soft-shadow rounded card holding the daily ring, league chip,
/// XP progress, and streak pill.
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
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DailyRing(
            pct: ringPct,
            xpToday: xpToday,
            size: 92,
            showGlow: false,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, ${_firstName(appState)}',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppThemeColors.text(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _dateLine(),
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.6,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.push(context,
                      SlideUpRoute(page: const LeagueScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: league.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 14, color: league.color),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            StriveRpg.rankLabel(level),
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: league.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: XpEngine.progress(
                        level, user?.currentXp ?? 0),
                    backgroundColor: AppThemeColors.border(context),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${user?.currentXp ?? 0} / ${XpEngine.xpForLevel(level)} XP TO LEVEL ${level + 1}',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.local_fire_department_rounded,
                          size: 15, color: AppColors.accent),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        streak > 0
                            ? '$streak day streak'
                            : 'Start a streak today',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.textSecondary(context),
                        ),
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
