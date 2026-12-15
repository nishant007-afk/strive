import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/providers/app_state.dart';
import '../coach/coach_screen.dart';
import '../profile/profile_screen.dart';
import 'today_screen.dart';
import 'widgets/home_dock.dart';
import 'widgets/home_sidebar.dart';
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
            child: HomeDock(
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
      drawer: const HomeSidebar(),
    );
  }
}
