import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../../data/models/user_model.dart';
import '../../core/utils/leagues.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../settings/settings_screen.dart';
import '../analytics/analytics_screen.dart';
import '../journey/journey_screen.dart';
import '../explore/explore_screen.dart';
import 'attributes_page.dart';
import 'league_screen.dart';
import 'achievements_page.dart';

const Color _accent = Color(0xFF5B5CFF);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final user = appState.currentUser;
        final rpg = appState.rpg;
        final level = user?.level ?? 1;
        final attributes = rpg.attributeSummaries().take(4).toList();
        final programs = rpg.programs
            .where((p) => p['status'] == 'active' || p['status'] == 'paused')
            .take(3)
            .toList();
        final achievements = buildAchievementList(appState);
        final unlockedCount = achievements.where((a) => a.unlocked).length;
        final events = rpg.xpEvents.reversed.take(8).toList();
        final titles = _earnedTitles(appState);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontal,
                vertical: AppLayout.pageVertical),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Hero(
                  user: user,
                  level: level,
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

                const SizedBox(height: 20),

                _StatBento(
                  level: level,
                  streak: user?.currentStreak ?? 0,
                  questsDone: user?.totalTasksCompleted ?? 0,
                  xpTotal: user?.totalXp ?? 0,
                ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: AppLayout.xxl),

                _NumberedHead('01', 'Attributes',
                    trailing: attributes.isEmpty
                        ? null
                        : _GhostAction(
                            label: 'All',
                            onTap: () => Navigator.push(context,
                                SlideUpRoute(page: const AttributesPage())),
                          )),
                if (attributes.isEmpty)
                  Text('No attributes yet.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppThemeColors.textTertiary(context)))
                else
                  ...attributes
                      .map((a) => _AttributeRow(attribute: a)),

                const SizedBox(height: AppLayout.xxl),

                _NumberedHead('02', 'Programs',
                    trailing: programs.isEmpty
                        ? _GhostAction(
                            label: 'Explore',
                            onTap: () => Navigator.push(context,
                                SlideUpRoute(page: const ExploreScreen())),
                          )
                        : null),
                if (programs.isEmpty)
                  Text('No active programs. Pick one in Explore.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppThemeColors.textTertiary(context)))
                else
                  ...programs.map((p) => _ProgramLine(rpg: rpg, program: p)),

                const SizedBox(height: AppLayout.xxl),

                _NumberedHead('03', 'Achievements'),
                AppSurface(
                  showShadow: true,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(20),
                  onTap: () => Navigator.push(context,
                      SlideUpRoute(page: const AchievementsPage())),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '$unlockedCount',
                        style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: AppThemeColors.text(context)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '/ ${achievements.length} unlocked',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.textTertiary(context)),
                      ),
                      const Spacer(),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.arrow_forward_rounded,
                            size: 18, color: _accent),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: AppLayout.xl),

                if (events.isNotEmpty) ...[
                  _NumberedHead('04', 'Recent Activity'),
                  AppSurface(
                    showShadow: true,
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    child: TimelineEvents(events: events),
                  ).animate().fadeIn(duration: 550.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: AppLayout.xxl),
                ],

                if (titles.isNotEmpty) ...[
                  _NumberedHead('05', 'Titles'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: titles
                        .map((t) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: _accent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: AppThemeColors.border(context),
                                    width: 1),
                              ),
                              child: Text(
                                t,
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        AppThemeColors.textSecondary(context)),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: AppLayout.xxl),
                ],

                _NumberedHead(titles.isEmpty ? '05' : '06', 'Account'),
                AppSurface(
                  showShadow: true,
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      AccountNavTile(
                        label: 'Analytics',
                        onTap: () => Navigator.push(context,
                            SlideUpRoute(page: const AnalyticsScreen())),
                      ),
                      Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
                      AccountNavTile(
                        label: 'Settings',
                        onTap: () => Navigator.push(context,
                            SlideUpRoute(page: const SettingsScreen())),
                      ),
                      Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
                      AccountNavTile(
                        label: 'Leagues',
                        onTap: () => Navigator.push(
                            context, SlideUpRoute(page: const LeagueScreen())),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: AppLayout.xl * 2),
              ],
            ),
          ),
        );
      },
    );
  }

  List<String> _earnedTitles(AppState appState) {
    final user = appState.currentUser;
    final rpg = appState.rpg;
    final level = user?.level ?? 1;
    final titles = <String>[];
    if (level >= 5) titles.add('Committed');
    if (level >= 10) titles.add('Consistent');
    final goldIndex = allLeagues.indexWhere((l) => l.name == 'Gold');
    final currentIndex =
        allLeagues.indexWhere((l) => l.name == getCurrentLeague(level).name);
    if (currentIndex >= goldIndex && currentIndex != -1) {
      titles.add('Gold Tier');
    }
    if (rpg.programs.any((p) => p['completedAt'] != null)) {
      titles.add('Finisher');
    }
    if ((user?.longestStreak ?? 0) >= 7) titles.add('Disciplined');
    if ((user?.totalTasksCompleted ?? 0) >= 50) titles.add('Taskmaster');
    return titles;
  }
}

class _Hero extends StatelessWidget {
  final UserModel? user;
  final int level;

  const _Hero({required this.user, required this.level});

  @override
  Widget build(BuildContext context) {
    final xpProgress = (user?.xpProgress ?? 0.0).clamp(0.0, 1.0);
    final nextLevel = user?.xpForNextLevel ?? 50;
    final currentXp = user?.currentXp ?? 0;

    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _accent.withValues(alpha: 0.12),
                ),
                child: Text(
                  '$level',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _accent,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'User',
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: AppThemeColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        StriveRpg.rankLabel(level).toUpperCase(),
                        softWrap: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: _accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: xpProgress),
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: AppThemeColors.border(context),
                valueColor: const AlwaysStoppedAnimation<Color>(_accent),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$currentXp / $nextLevel XP to level ${level + 1}',
            softWrap: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBento extends StatelessWidget {
  final int level;
  final int streak;
  final int questsDone;
  final int xpTotal;

  const _StatBento({
    required this.level,
    required this.streak,
    required this.questsDone,
    required this.xpTotal,
  });

  Widget _cell(BuildContext context, String label, String value,
      {bool right = false}) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(right ? 16 : 0, 18, right ? 0 : 16, 18),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                softWrap: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppThemeColors.textTertiary(context),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  softWrap: false,
                  maxLines: 1,
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    letterSpacing: -0.5,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // White soft-shadow card: values use the theme text color on the card
    // surface, fixing the old black-block/dark-text contrast failure.
    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Row(
              children: [
                _cell(context, 'Level', '$level'),
                Container(
                    width: 1,
                    height: 84,
                    color: AppThemeColors.border(context)),
                _cell(context, 'Streak', '$streak', right: true),
              ],
            ),
            Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
            Row(
              children: [
                _cell(context, 'Quests done', '$questsDone'),
                Container(
                    width: 1,
                    height: 84,
                    color: AppThemeColors.border(context)),
                _cell(context, 'XP total', '$xpTotal', right: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;
  final Widget? trailing;

  const _NumberedHead(this.index, this.title, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              index,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _GhostAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GhostAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _accent,
          ),
        ),
      ),
    );
  }
}

class _AttributeRow extends StatelessWidget {
  final Map<String, dynamic> attribute;

  const _AttributeRow({required this.attribute});

  @override
  Widget build(BuildContext context) {
    final key = attribute['key'] as String;
    final meta = kAttributes.firstWhere(
      (a) => a.key == key,
      orElse: () => AttrMeta(key, key),
    );
    final level = (attribute['level'] as num?)?.toInt() ?? 0;
    final progress =
        ((attribute['progress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0);
    final delta = (attribute['delta'] as num?)?.toInt() ?? 0;
    final xp = (attribute['xp'] as num?)?.toInt() ?? 0;

    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meta.label,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Lv $level',
                  softWrap: false,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppThemeColors.border(context),
                    valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                  ),
                ),
              ),
              if (xp != 0 || delta != 0) const SizedBox(width: 12),
              if (xp != 0 || delta != 0)
                Text(
                  '${delta > 0 ? '+' : ''}$delta% month',
                  softWrap: false,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: delta > 0
                        ? AppColors.success
                        : delta < 0
                            ? AppColors.danger
                            : AppThemeColors.textTertiary(context),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgramLine extends StatelessWidget {
  final StriveRpg rpg;
  final Map<String, dynamic> program;

  const _ProgramLine({required this.rpg, required this.program});

  @override
  Widget build(BuildContext context) {
    final percent = (rpg.programProgress(program) * 100).round();

    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const JourneyScreen())),
      child: Row(
        children: [
          Expanded(
            child: Text(
              program['title'] as String? ?? '',
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$percent%',
              softWrap: false,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineEvents extends StatelessWidget {
  final List<Map<String, dynamic>> events;

  const TimelineEvents({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < events.length; i++) ...[
          if (i > 0)
            Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
          _eventRow(context, events[i]),
        ],
      ],
    );
  }

  Widget _eventRow(BuildContext context, Map<String, dynamic> event) {
    final source = event['source'] as String? ?? '';
    final xp = (event['xp'] as num?)?.toInt() ?? 0;
    final t = DateTime.tryParse(event['t'] as String? ?? '');

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  source,
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t != null ? _formatTime(t) : '',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '+$xp XP',
            softWrap: false,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _accent,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[t.month - 1]} ${t.day}';
  }
}

class AccountNavTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const AccountNavTile({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppThemeColors.textTertiary(context)),
          ],
        ),
      ),
    );
  }
}
