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
    return Text(text,
        style: GoogleFonts.poppins(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppThemeColors.text(context)));
  }
}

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
    }

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text('Leagues',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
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

    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: current.color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shield_rounded, size: 27, color: current.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(current.name,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.05,
                          color: current.color)),
                  const SizedBox(height: 4),
                  Text(
                      '${StriveRpg.rankLabel(level)} · Level $level',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.textSecondary(context))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Progress rail to next league
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: AppThemeColors.border(context),
            valueColor: AlwaysStoppedAnimation<Color>(current.color),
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
      ),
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
    final tint = league.color;
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      color: isCurrent ? tint.withValues(alpha: 0.07) : null,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: unlocked
                  ? tint.withValues(alpha: 0.14)
                  : AppThemeColors.border(context).withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: Icon(
              unlocked ? Icons.shield_rounded : Icons.lock_rounded,
              size: 22,
              color: unlocked
                  ? tint
                  : AppThemeColors.textTertiary(context),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(league.name,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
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
                      fontSize: 12.5,
                      color: AppThemeColors.textTertiary(context)),
                ),
                if (unlocked && !isCurrent) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _leagueFill(league, level),
                      backgroundColor: AppThemeColors.border(context),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(league.color),
                      minHeight: 5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('CURRENT',
                  style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.success)),
            )
          else if (unlocked)
            Text('${index + 1}'.padLeft(2, '0'),
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }
}
