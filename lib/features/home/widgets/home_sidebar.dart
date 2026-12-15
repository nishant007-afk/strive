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

/// App drawer menu (progress/tools/system groups) for [HomeScreen].
class HomeSidebar extends StatelessWidget {
  const HomeSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <Map<String, List<Map<String, dynamic>>>>[
      {
        'PROGRESS': [
          {'icon': Icons.auto_graph_rounded, 'label': 'Weekly Review', 'color': AppColors.info, 'page': const WeeklyReviewScreen()},
          {'icon': Icons.auto_awesome, 'label': 'Future Me', 'color': AppColors.secondary, 'page': const FutureMeScreen()},
          {'icon': Icons.emoji_events_rounded, 'label': 'Leagues', 'color': AppColors.primary, 'page': const LeagueScreen()},
        ],
      },
      {
        'TOOLS': [
          {'icon': Icons.bolt_rounded, 'label': 'Challenges', 'color': AppColors.warning, 'page': const DailyChallengesScreen()},
          {'icon': Icons.timer_outlined, 'label': 'Focus', 'color': AppColors.accent, 'page': const FocusScreen()},
          {'icon': Icons.calendar_month_outlined, 'label': 'Calendar', 'color': AppColors.warning, 'page': const CalendarScreen()},
        ],
      },
      {
        'SYSTEM': [
          {'icon': Icons.settings_outlined, 'label': 'Settings', 'color': AppColors.primary, 'page': const SettingsScreen()},
          {'icon': Icons.help_outline_rounded, 'label': 'Help', 'color': AppColors.primary, 'page': const HelpTutorialScreen()},
        ],
      },
    ];

    final rows = <Widget>[];
    for (var g = 0; g < groups.length; g++) {
      if (g > 0) rows.add(const Divider(height: 1));
      rows.add(Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6, left: 16, right: 16),
        child: Text(
          groups[g].keys.first,
          style: GoogleFonts.poppins(
            fontSize: 13,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
            color: AppThemeColors.textTertiary(context),
          ),
        ),
      ));
      for (final item in groups[g].values.first) {
        rows.add(ListTile(
          leading: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 22),
          title: Text(item['label'] as String, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppThemeColors.text(context))),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context, SlideUpRoute(page: item['page'] as Widget));
          },
        ));
      }
    }

    return Drawer(
      backgroundColor: AppThemeColors.background(context),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  StriveLogo(size: 32, borderRadius: 8, showGlow: false),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Strive', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppThemeColors.text(context))),
                      Text('Menu', style: GoogleFonts.poppins(fontSize: 12, color: AppThemeColors.textSecondary(context))),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: rows,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
