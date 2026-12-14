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

const Color _accent = Color(0xFF5B5CFF);
const Color _block = Color(0xFF14141B);
const Color _hairline = Color(0x14FFFFFF);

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
        final achievements = _buildAchievementList(appState);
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
                  ...attributes.asMap().entries.map((e) {
                    final rows = <Widget>[];
                    if (e.key > 0) {
                      rows.add(const Divider(
                          height: 1, thickness: 1, color: _hairline));
                    }
                    rows.add(_AttributeRow(attribute: e.value));
                    return Column(children: rows);
                  }),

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
                  ...programs.asMap().entries.map((e) {
                    final rows = <Widget>[];
                    if (e.key > 0) {
                      rows.add(const Divider(
                          height: 1, thickness: 1, color: _hairline));
                    }
                    rows.add(_ProgramLine(rpg: rpg, program: e.value));
                    return Column(children: rows);
                  }),

                const SizedBox(height: AppLayout.xxl),

                _NumberedHead('03', 'Achievements'),
                InkWell(
                  onTap: () => Navigator.push(context,
                      SlideUpRoute(page: const _AchievementsPage())),
                  onTapDown: (_) => HapticFeedback.lightImpact(),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$unlockedCount',
                          style: GoogleFonts.poppins(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              height: 1,
                              color: AppThemeColors.text(context)),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '/ ${achievements.length}',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppThemeColors.textTertiary(context)),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppThemeColors.textTertiary(context)),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: AppLayout.xl),

                if (events.isNotEmpty) ...[
                  _NumberedHead('04', 'Recent Activity'),
                  TimelineEvents(events: events)
                      .animate()
                      .fadeIn(duration: 550.ms)
                      .slideY(begin: 0.1, end: 0),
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
                                borderRadius: BorderRadius.circular(999),
                                border:
                                    Border.all(color: _hairline, width: 1),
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
                Column(
                  children: [
                    AccountNavTile(
                      label: 'Analytics',
                      onTap: () => Navigator.push(context,
                          SlideUpRoute(page: const AnalyticsScreen())),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),
                    AccountNavTile(
                      label: 'Settings',
                      onTap: () => Navigator.push(context,
                          SlideUpRoute(page: const SettingsScreen())),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),
                    AccountNavTile(
                      label: 'Leagues',
                      onTap: () => Navigator.push(
                          context, SlideUpRoute(page: const LeagueScreen())),
                    ),
                  ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _accent.withValues(alpha: 0.14),
              ),
              child: Text(
                '$level',
                style: GoogleFonts.poppins(
                  fontSize: 26,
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
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _hairline, width: 1),
                        ),
                        child: Text(
                          StriveRpg.rankLabel(level),
                          softWrap: false,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: AppThemeColors.textSecondary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  tween: Tween<double>(begin: 0, end: xpProgress),
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 3,
                    backgroundColor: _hairline,
                    valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$currentXp / $nextLevel XP',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ],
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
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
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
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1,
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
    return Container(
      decoration: BoxDecoration(
        color: _block,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Row(
            children: [
              _cell(context, 'Level', '$level'),
              Container(width: 1, height: 84, color: _hairline),
              _cell(context, 'Streak', '$streak', right: true),
            ],
          ),
          Container(height: 1, color: _hairline),
          Row(
            children: [
              _cell(context, 'Quests done', '$questsDone'),
              Container(width: 1, height: 84, color: _hairline),
              _cell(context, 'XP total', '$xpTotal', right: true),
            ],
          ),
        ],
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
          Text(
            index,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: _accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: AppThemeColors.textTertiary(context),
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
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
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
              Text(
                'Lv $level',
                softWrap: false,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    backgroundColor: _hairline,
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

    return InkWell(
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const JourneyScreen())),
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                program['title'] as String? ?? '',
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              softWrap: false,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _accent,
              ),
            ),
          ],
        ),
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
          if (i > 0) const Divider(height: 1, thickness: 1, color: _hairline),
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

class AchievementTile extends StatelessWidget {
  final _AchievementData achievement;
  final VoidCallback? onTap;
  final bool showDetail;

  const AchievementTile({
    super.key,
    required this.achievement,
    this.onTap,
    this.showDetail = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(
              achievement.unlocked ? achievement.icon : Icons.lock_rounded,
              size: 22,
              color: achievement.unlocked
                  ? achievement.color
                  : AppThemeColors.textTertiary(context),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (showDetail)
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppThemeColors.textTertiary(context)),
          ],
        ),
      ),
    );
  }
}

class _AchievementsPage extends StatelessWidget {
  const _AchievementsPage();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final achievements = _buildAchievementList(appState);
        final unlocked = achievements.where((a) => a.unlocked).length;

        return Scaffold(
          backgroundColor: AppThemeColors.background(context),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppThemeColors.text(context)),
            ),
            title: Text('Achievements',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context))),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppLayout.pageHorizontal, vertical: AppLayout.pageVertical),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: achievements.isEmpty
                              ? 0
                              : unlocked / achievements.length,
                          strokeWidth: 4,
                          backgroundColor: _hairline,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(_accent),
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$unlocked',
                                style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppThemeColors.text(context)),
                              ),
                              Text(
                                '/ ${achievements.length}',
                                softWrap: false,
                                maxLines: 1,
                                style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        AppThemeColors.textTertiary(context)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your Progress',
                            softWrap: true,
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppThemeColors.text(context))),
                        const SizedBox(height: 4),
                        Text('$unlocked of ${achievements.length} unlocked',
                            softWrap: true,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppThemeColors.textSecondary(context))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Column(
                children: [
                  for (var i = 0; i < achievements.length; i++) ...[
                    if (i > 0) const Divider(height: 1, thickness: 1, color: _hairline),
                    AchievementTile(
                      achievement: achievements[i],
                      onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => Dialog(
                        backgroundColor: Colors.transparent,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppThemeColors.card(dialogContext),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: achievements[i].color.withValues(alpha: 0.1),
                                ),
                                child: Icon(
                                  achievements[i].icon,
                                  size: 32,
                                  color: achievements[i].color,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                achievements[i].title,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppThemeColors.text(dialogContext))),
                              const SizedBox(height: 8),
                              Text(
                                achievements[i].description,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppThemeColors.textSecondary(
                                        dialogContext))),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    achievements[i].unlocked
                                        ? Icons.check_circle_rounded
                                        : Icons.lock_rounded,
                                    color: achievements[i].unlocked
                                        ? AppColors.success
                                        : AppThemeColors.textTertiary(
                                            dialogContext),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    achievements[i].unlocked
                                        ? 'Unlocked'
                                        : 'Locked',
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: achievements[i].unlocked
                                            ? AppColors.success
                                            : AppThemeColors.textTertiary(
                                                dialogContext)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: _accent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    'Keep going',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }
}

class _AchievementData {
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;
  final Color color;

  const _AchievementData(
      this.icon, this.title, this.description, this.unlocked, this.color);
}

List<_AchievementData> _buildAchievementList(AppState appState) {
  final user = appState.currentUser;
  final streak = user?.currentStreak ?? 0;
  final longest = user?.longestStreak ?? 0;
  final tasks = user?.totalTasksCompleted ?? 0;
  final habits = user?.totalHabitsCompleted ?? 0;
  final level = user?.level ?? 1;
  final rpg = appState.rpg;

  return [
    _AchievementData(Icons.task_alt_rounded, 'First Quest',
        'Complete your first quest', tasks >= 1, AppColors.success),
    _AchievementData(Icons.local_fire_department_rounded, 'Warm Up',
        'Reach a 3-day streak', streak >= 3, AppColors.warning),
    _AchievementData(Icons.local_fire_department_rounded, 'On Fire',
        'Reach a 7-day streak', streak >= 7, AppColors.warning),
    _AchievementData(Icons.loop_rounded, 'Habit Builder',
        'Complete 50 habits', habits >= 50, _accent),
    _AchievementData(Icons.fitness_center_rounded, 'Fitness Start',
        'Complete 10 habits', habits >= 10, AppColors.danger),
    _AchievementData(Icons.workspace_premium_rounded, 'Dedicated',
        'Reach a 30-day streak', streak >= 30, AppColors.accent),
    _AchievementData(Icons.task_alt_rounded, 'Finisher',
        'Complete 100 quests', tasks >= 100, AppColors.secondary),
    _AchievementData(Icons.emoji_events_rounded, 'Champion',
        'Complete 50 quests', tasks >= 50, AppColors.accent),
    _AchievementData(Icons.trending_up_rounded, 'Level Up',
        'Reach level 5', level >= 5, _accent),
    _AchievementData(Icons.military_tech_rounded, 'Legend',
        'Reach a 100-day streak', streak >= 100, AppColors.danger),
    _AchievementData(
        Icons.rocket_launch_rounded,
        'First Program',
        'Finish a full program',
        rpg.programs.any((p) => p['completedAt'] != null),
        _accent),
    _AchievementData(Icons.workspace_premium_rounded, 'Rank Up',
        'Reach level 10', level >= 10, AppColors.secondary),
    _AchievementData(Icons.psychology_rounded, 'Confidence Builder',
        'Earn 300 confidence XP', rpg.attrXp('confidence') >= 300, AppColors.info),
    _AchievementData(Icons.school_rounded, 'Academic Comeback',
        'Earn 300 academics XP', rpg.attrXp('academics') >= 300, AppColors.study),
    _AchievementData(Icons.phone_iphone_rounded, 'Digital Reset',
        'Earn 300 digital control XP', rpg.attrXp('digital') >= 300, AppColors.danger),
    _AchievementData(Icons.event_available_rounded, '30 Day Discipline',
        'Log a 30-day best streak', longest >= 30, AppColors.discipline),
    _AchievementData(Icons.flag_rounded, '100 Day Journey',
        'Log a 100-day best streak', longest >= 100, AppColors.accent),
  ];
}
