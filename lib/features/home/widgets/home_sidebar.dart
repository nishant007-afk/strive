import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/navigation/route_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../widgets/strive_logo.dart';
import '../../daily_challenges/daily_challenges_screen.dart';
import '../../future_me/future_me_screen.dart';
import '../../weekly/weekly_review_screen.dart';
import '../../profile/league_screen.dart';
import '../../settings/help_tutorial_screen.dart';
import '../../settings/settings_screen.dart';
import '../../focus/focus_screen.dart';
import '../../calendar/calendar_screen.dart';

/// App drawer menu (progress/tools/system groups) for [HomeScreen],
/// restyled in the DailyFlutterUI language: unified indigo-tinted icon
/// circles, rounded ripple rows, and a pinned brand footer.
class HomeSidebar extends StatelessWidget {
  const HomeSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <(String, List<(IconData, String, Widget)>)>[
      (
        'PROGRESS',
        [
          (Icons.auto_graph_rounded, 'Weekly Review', const WeeklyReviewScreen()),
          (Icons.auto_awesome, 'Future Me', const FutureMeScreen()),
          (Icons.emoji_events_rounded, 'Leagues', const LeagueScreen()),
        ],
      ),
      (
        'TOOLS',
        [
          (Icons.bolt_rounded, 'Challenges', const DailyChallengesScreen()),
          (Icons.timer_outlined, 'Focus', const FocusScreen()),
          (Icons.calendar_month_outlined, 'Calendar', const CalendarScreen()),
        ],
      ),
      (
        'SYSTEM',
        [
          (Icons.settings_outlined, 'Settings', const SettingsScreen()),
          (Icons.help_outline_rounded, 'Help', const HelpTutorialScreen()),
        ],
      ),
    ];

    final rows = <Widget>[];
    for (final (title, items) in groups) {
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 8),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: AppThemeColors.textTertiary(context),
          ),
        ),
      ));
      for (final (icon, label, page) in items) {
        rows.add(
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, SlideUpRoute(page: page));
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 20, color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(label,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppThemeColors.text(context))),
                    ),
                    Icon(Icons.arrow_forward_rounded,
                        size: 18, color: AppThemeColors.textTertiary(context)),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }

    return Drawer(
      backgroundColor: AppThemeColors.card(context),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  const StriveLogo(size: 44, borderRadius: 12),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Strive',
                            softWrap: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: AppThemeColors.text(context))),
                        const SizedBox(height: 2),
                        Text('Level up your life',
                            softWrap: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppThemeColors.textSecondary(context))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(
                height: 1,
                thickness: 1,
                color: AppThemeColors.border(context)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                children: rows,
              ),
            ),
            Divider(
                height: 1,
                thickness: 1,
                color: AppThemeColors.border(context)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  const StriveLogo(
                      size: 28, borderRadius: 8, showGlow: false),
                  const SizedBox(height: 8),
                  Text('Strive v1.0.60',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.textSecondary(context))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
