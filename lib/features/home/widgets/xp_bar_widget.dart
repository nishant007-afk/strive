import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../core/utils/leagues.dart';
import '../../../core/navigation/route_transitions.dart';
import '../../../features/profile/league_screen.dart';
import '../../../data/models/user_model.dart';
import 'package:strive/core/theme/app_layout.dart';

class XpBarWidget extends StatelessWidget {
  final UserModel? user;

  const XpBarWidget({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final xpProgress = user?.xpProgress ?? 0.0;
    final currentXp = user?.currentXp ?? 0;
    final xpForNext = user?.xpForNextLevel ?? 50;
    final level = user?.level ?? 1;
    final league = getCurrentLeague(level);
    final nextLeague = getNextLeague(level);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context, SlideUpRoute(page: const LeagueScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: league.color,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(
                        children: [
                          Icon(league.icon, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            league.name,
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$currentXp / $xpForNext XP',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
              Text(
                '${(xpProgress * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: xpProgress,
              backgroundColor: AppThemeColors.border(context),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            nextLeague != null
                ? 'Level $level · ${(leagueProgress(level) * 100).round()}% to ${nextLeague.name}'
                : 'Level $level · Top tier reached',
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }
}
