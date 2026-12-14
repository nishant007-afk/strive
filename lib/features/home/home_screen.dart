import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../coach/coach_screen.dart';
import '../profile/profile_screen.dart';
import '../calendar/calendar_screen.dart';
import '../focus/focus_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/strive_logo.dart';

import '../daily_challenges/daily_challenges_screen.dart';
import '../future_me/future_me_screen.dart';
import '../weekly/weekly_review_screen.dart';
import '../profile/league_screen.dart';
import '../settings/help_tutorial_screen.dart';
import 'today_screen.dart';
import '../journey/journey_screen.dart';
import '../explore/explore_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const TodayScreen(),
    const JourneyScreen(),
    const ExploreScreen(),
    const CoachScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final journeyCount =
        context.watch<AppState>().rpg.activePrograms.length;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 88),
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _FloatingDock(
              currentIndex: _currentIndex,
              journeyCount: journeyCount,
              onSelect: (index) {
                HapticFeedback.lightImpact();
                setState(() => _currentIndex = index);
              },
            ),
          ),
        ],
      ),
      drawer: _buildSidebar(context),
    );
  }

  Widget _buildSidebar(BuildContext context) {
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

class _FloatingDock extends StatelessWidget {
  final int currentIndex;
  final int journeyCount;
  final ValueChanged<int> onSelect;

  const _FloatingDock({
    required this.currentIndex,
    required this.journeyCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: AppThemeColors.isDark(context) ? const Color(0xF017171F) : Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppThemeColors.isDark(context) ? Colors.white.withValues(alpha: 0.06) : AppThemeColors.border(context),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppThemeColors.isDark(context) ? Colors.black.withValues(alpha: 0.45) : Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _DockItem(
                    icon: Icons.today_outlined,
                    activeIcon: Icons.today_rounded,
                    active: currentIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                  _DockItem(
                    icon: Icons.timeline_outlined,
                    activeIcon: Icons.timeline_rounded,
                    badge: journeyCount,
                    active: currentIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                  _DockItem(
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore_rounded,
                    active: currentIndex == 2,
                    onTap: () => onSelect(2),
                  ),
                  _DockItem(
                    icon: Icons.self_improvement_outlined,
                    activeIcon: Icons.self_improvement_rounded,
                    active: currentIndex == 3,
                    onTap: () => onSelect(3),
                  ),
                  _DockItem(
                    icon: Icons.person_outlined,
                    activeIcon: Icons.person_rounded,
                    active: currentIndex == 4,
                    onTap: () => onSelect(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final int badge;
  final bool active;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 52,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              child: AnimatedScale(
                scale: active ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Icon(
                  active ? activeIcon : icon,
                  size: 23,
                  color: active
                      ? AppColors.primary
                      : AppThemeColors.textTertiary(context),
                ),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

