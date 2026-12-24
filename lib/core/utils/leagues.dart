import 'package:flutter/material.dart';

class League {
  final String name;
  final Color color;
  final IconData icon;
  final int startLevel;
  final int? endLevel;

  const League({
    required this.name,
    required this.color,
    required this.icon,
    required this.startLevel,
    this.endLevel,
  });
}

const List<League> _leagues = [
  League(
      name: 'Bronze',
      color: Color(0xFFCD7F32),
      icon: Icons.emoji_events_rounded,
      startLevel: 1,
      endLevel: 4),
  League(
      name: 'Silver',
      color: Color(0xFFBFC4CA),
      icon: Icons.emoji_events_rounded,
      startLevel: 5,
      endLevel: 9),
  League(
      name: 'Gold',
      color: Color(0xFFD4AF37),
      icon: Icons.emoji_events_rounded,
      startLevel: 10,
      endLevel: 14),
  League(
      name: 'Platinum',
      color: Color(0xFF6FD3E0),
      icon: Icons.emoji_events_rounded,
      startLevel: 15,
      endLevel: 19),
  League(
      name: 'Diamond',
      color: Color(0xFF7FB2F0),
      icon: Icons.emoji_events_rounded,
      startLevel: 20,
      endLevel: 24),
  League(
      name: 'Master',
      color: Color(0xFFB388FF),
      icon: Icons.emoji_events_rounded,
      startLevel: 25,
      endLevel: 29),
  League(
      name: 'Grandmaster',
      color: Color(0xFFFF8A65),
      icon: Icons.workspace_premium_rounded,
      startLevel: 30,
      endLevel: 34),
  League(
      name: 'Epic',
      color: Color(0xFF4DB6AC),
      icon: Icons.workspace_premium_rounded,
      startLevel: 35,
      endLevel: 39),
  League(
      name: 'Legend',
      color: Color(0xFFF06FB0),
      icon: Icons.workspace_premium_rounded,
      startLevel: 40,
      endLevel: 44),
  League(
      name: 'Mythic',
      color: Color(0xFFFF6F91),
      icon: Icons.workspace_premium_rounded,
      startLevel: 45,
      endLevel: 49),
  League(
      name: 'Eternal',
      color: Color(0xFFFFD54F),
      icon: Icons.workspace_premium_rounded,
      startLevel: 50,
      endLevel: null),
];

League getCurrentLeague(int level) {
  for (final league in _leagues) {
    if (level >= league.startLevel &&
        (league.endLevel == null || level <= league.endLevel!)) {
      return league;
    }
  }
  return _leagues.last;
}

League? getNextLeague(int level) {
  final current = getCurrentLeague(level);
  final index = _leagues.indexOf(current);
  if (index < _leagues.length - 1) return _leagues[index + 1];
  return null;
}

double leagueProgress(int level) {
  final current = getCurrentLeague(level);
  if (current.endLevel == null) return 1.0;
  return (level - current.startLevel) /
      (current.endLevel! - current.startLevel + 1);
}

List<League> get allLeagues => _leagues;
