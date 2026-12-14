import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/utils/leagues.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

class _Eyebrow extends StatelessWidget {
  final String text;
  const _Eyebrow(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(),
        style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppThemeColors.textTertiary(context)));
  }
}

Widget _hairline(BuildContext context) => Divider(
    height: 1,
    thickness: 0.5,
    color: AppThemeColors.border(context).withValues(alpha: 0.6));

class LeagueScreen extends StatelessWidget {
  const LeagueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final level = context.read<AppState>().currentUser?.level ?? 1;
    final current = getCurrentLeague(level);
    final next = getNextLeague(level);

    final rows = <Widget>[];
    for (var i = 0; i < allLeagues.length; i++) {
      final league = allLeagues[i];
      final unlocked = league.startLevel <= level;
      final isCurrent = league.name == current.name;
      rows.add(
        _LeagueRow(
          league: league,
          level: level,
          unlocked: unlocked,
          isCurrent: isCurrent,
          index: i,
        ).animate().fadeIn(duration: (500 + i * 50).ms).slideY(begin: 0.1, end: 0),
      );
      if (i < allLeagues.length - 1) rows.add(_hairline(context));
    }

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: AppThemeColors.background(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppThemeColors.text(context)),
        ),
        title: Text('Leagues',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
            top: AppLayout.pageVertical,
            left: AppLayout.pageHorizontal,
            right: AppLayout.pageHorizontal,
            bottom: AppLayout.xl),
        children: [
          const _Eyebrow('Current League'),
          const SizedBox(height: 12),
          _CurrentLeagueSection(
            current: current,
            level: level,
            next: next,
          ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

          const SizedBox(height: 28),

          const _Eyebrow('All Ranks'),
          const SizedBox(height: 12),

          ...rows,
        ],
      ),
    );
  }
}

class _CurrentLeagueSection extends StatelessWidget {
  final League current;
  final int level;
  final League? next;

  const _CurrentLeagueSection({
    required this.current,
    required this.level,
    required this.next,
  });

  @override
  Widget build(BuildContext context) {
    final progress = leagueProgress(level).clamp(0.0, 1.0);
    final end = current.endLevel;
    final start = current.startLevel;
    final levelInLeague = (level - start + 1).clamp(1, (end ?? start) - start + 1);
    final maxLevelsInLeague = (end ?? start) - start + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(current.name,
            softWrap: true,
            style: GoogleFonts.poppins(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                height: 1.05,
                color: current.color)),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('LEVEL $level',
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppThemeColors.textTertiary(context))),
            const SizedBox(width: 12),
            Icon(Icons.shield_rounded, size: 13, color: current.color),
            const SizedBox(width: 4),
            Text(StriveRpg.rankLabel(level).toUpperCase(),
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: current.color)),
          ],
        ),
        const SizedBox(height: 24),

        // Progress rail to next league
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppThemeColors.border(context).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Positioned.fill(
                child: FractionallySizedBox(
                  widthFactor: progress,
                  alignment: Alignment.centerLeft,
                  child: Container(
                      decoration: BoxDecoration(
                    color: current.color,
                    borderRadius: BorderRadius.circular(3),
                  )),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Level $levelInLeague of $maxLevelsInLeague',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppThemeColors.textTertiary(context))),
            if (next != null)
              Expanded(
                child: Text(
                    '${(progress * 100).round()}% to ${next!.name}. Close the gap.',
                    textAlign: TextAlign.right,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.textSecondary(context))),
              )
            else
              Text('Top tier reached.',
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: current.color)),
          ],
        ),
      ],
    );
  }
}

class _LeagueRow extends StatelessWidget {
  final League league;
  final int level;
  final bool unlocked;
  final bool isCurrent;
  final int index;

  const _LeagueRow({
    required this.league,
    required this.level,
    required this.unlocked,
    required this.isCurrent,
    required this.index,
  });

  double _leagueFill(League league, int level) {
    final end = league.endLevel;
    if (end == null || end <= league.startLevel) return 1.0;
    return ((level - league.startLevel + 1) / (end - league.startLevel + 1))
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text((index + 1).toString().padLeft(2, '0'),
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: unlocked
                          ? (isCurrent
                              ? league.color
                              : AppThemeColors.text(context))
                          : AppThemeColors.textTertiary(context))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(league.name,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: unlocked
                              ? AppThemeColors.text(context)
                              : AppThemeColors.textTertiary(context))),
                  const SizedBox(height: 2),
                  Text(
                    unlocked
                        ? (league.endLevel == null
                            ? 'Top tier'
                            : 'Levels ${league.startLevel}–${league.endLevel}')
                        : 'Unlocks at level ${league.startLevel}',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppThemeColors.textTertiary(context)),
                  ),
                  if (unlocked && !isCurrent) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: _leagueFill(league, level),
                        backgroundColor:
                            AppThemeColors.border(context).withValues(alpha: 0.5),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(league.color),
                        minHeight: 3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (isCurrent)
              Text('CURRENT',
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.success))
            else if (!unlocked)
              Icon(Icons.lock_rounded,
                  size: 16, color: AppThemeColors.textTertiary(context)),
          ],
        ),
      ),
    );
  }
}
