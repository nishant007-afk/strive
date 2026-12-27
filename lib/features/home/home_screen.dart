import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import '../coach/coach_screen.dart';
import '../profile/profile_screen.dart';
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
    final journeyCount = context.watch<AppState>().rpg.activePrograms.length;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppThemeColors.card(context),
          indicatorColor: AppColors.primary.withValues(alpha: 0.14),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected
                  ? AppColors.primary
                  : AppThemeColors.textTertiary(context),
              size: 22,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? AppColors.primary
                  : AppThemeColors.textTertiary(context),
            );
          }),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppThemeColors.border(context), width: 1),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            height: 68,
            elevation: 0,
            onDestinationSelected: (index) {
              HapticFeedback.lightImpact();
              setState(() => _currentIndex = index);
            },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today_rounded),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: journeyCount > 0,
                label: Text('$journeyCount'),
                child: const Icon(Icons.timeline_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: journeyCount > 0,
                label: Text('$journeyCount'),
                child: const Icon(Icons.timeline_rounded),
              ),
              label: 'Journey',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Explore',
            ),
            const NavigationDestination(
              icon: Icon(Icons.self_improvement_outlined),
              selectedIcon: Icon(Icons.self_improvement_rounded),
              label: 'Coach',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
      ),
    );
  }
}
