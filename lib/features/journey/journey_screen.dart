import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../../core/data/strive_rpg.dart';
import '../tasks/tasks_screen.dart';
import '../habits/habits_screen.dart';
import '../profile/attributes_page.dart';
import '../../widgets/action_feedback.dart';

const Color _accent = Color(0xFF5B5CFF);
const Color _hairline = Color(0x14FFFFFF);
const List<String> _phases = ['Foundation', 'Build', 'Strengthen', 'Master'];

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  final Set<String> _expandedPrograms = {};

  void _notify(AppState appState) {
    appState.notifyListeners();
    if (mounted) setState(() {});
  }

  Future<void> _completeMission(AppState appState, String programId) async {
    HapticFeedback.lightImpact();
    final res = await appState.completeMissionQuest(programId);
    if (!mounted) return;
    if (res != null) {
      final mission = res['mission'] as Map<String, dynamic>;
      showXpOverlay(context, (mission['xp'] as num).toInt());
    }
    setState(() {});
  }

  Future<void> _removeProgram(BuildContext context, AppState appState, Map<String, dynamic> program) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeColors.card(dialogContext),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppThemeColors.border(dialogContext), width: 0.5),
        ),
        title: Text('Remove program?',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppThemeColors.text(dialogContext))),
        content: Text(
          '${program['title']} will be removed with its progress.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppThemeColors.textSecondary(dialogContext), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 13)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Remove',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await appState.rpg.removeProgram(program['id'] as String);
    _expandedPrograms.remove(program['id'] as String);
    _notify(appState);
  }

  int _doneMissionCount(StriveRpg rpg, Map<String, dynamic> program) {
    final total = StriveRpg.missionsOf(program['id'] as String).length;
    final doneIdx = List<int>.from(program['doneMissionIdx'] as List? ?? []);
    final adapted = program['adapted'] == true;
    var remaining = 0;
    for (var i = 0; i < total; i++) {
      if (doneIdx.contains(i)) continue;
      if (adapted && i % 3 == 2) continue;
      remaining++;
    }
    return total - remaining;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final rpg = appState.rpg;
    final programs = rpg.programs;

    final openPrograms = [
      ...programs.where((p) => p['status'] == 'active'),
      ...programs.where((p) => p['status'] == 'paused'),
    ];
    final completedPrograms =
        programs.where((p) => p['status'] == 'completed').toList();

    var totalMissions = 0;
    var doneMissions = 0;
    for (final p in programs) {
      final count = StriveRpg.missionsOf(p['id'] as String).length;
      if (count == 0) continue;
      totalMissions += count;
      doneMissions += _doneMissionCount(rpg, p);
    }
    final railFill = totalMissions == 0 ? 0.0 : doneMissions / totalMissions;
    final phaseIdx = ((railFill * 4).floor()).clamp(0, 3).toInt();
    final phase = _phases[phaseIdx];

    final activeHabits = appState.habits.where((h) => h.isActive).length;
    final doneToday = appState.activeHabitsCompletedToday;

    final recentTasks = [...appState.tasks]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final lastTasks = recentTasks.take(5).toList();

    final attributes = rpg.attributeSummaries().take(4).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.pageHorizontal, vertical: AppLayout.pageVertical),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Journey',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: _accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              phase.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 42,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: railFill.clamp(0.0, 1.0)),
              builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 3,
                  backgroundColor: _hairline,
                  valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              totalMissions == 0
                  ? 'No missions yet. Pick a program below.'
                  : '$doneMissions of $totalMissions missions done. Keep moving.',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppThemeColors.textSecondary(context),
              ),
            ),

            const SizedBox(height: AppLayout.xxl),

            _NumberedHead('01', 'Active Programs'),
            if (openPrograms.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Nothing running. Start one in Explore.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppThemeColors.textTertiary(context)),
                ),
              )
            else
              ...openPrograms.asMap().entries.map((entry) {
                final p = entry.value;
                return _ProgramRow(
                  program: p,
                  rpg: rpg,
                  isExpanded: _expandedPrograms.contains(p['id']),
                  onExpand: () => setState(() {
                    _expandedPrograms.contains(p['id'])
                        ? _expandedPrograms.remove(p['id'])
                        : _expandedPrograms.add(p['id'] as String);
                  }),
                  onMissionComplete: (programId) => _completeMission(appState, programId),
                  onPause: () async {
                    await appState.rpg.pauseProgram(p['id'] as String);
                    _notify(appState);
                  },
                  onResume: () async {
                    await appState.rpg.resumeProgram(p['id'] as String);
                    _notify(appState);
                  },
                  onRemove: () => _removeProgram(context, appState, p),
                  missionRows: _missionRows(context, appState, rpg, p),
                );
              }),

            if (completedPrograms.isNotEmpty) ...[
              const SizedBox(height: AppLayout.xxl),
              _NumberedHead('02', 'Completed'),
              ...completedPrograms.map(_completedRow),
            ],

            const SizedBox(height: AppLayout.xxl),

            _NumberedHead(completedPrograms.isEmpty ? '02' : '03', 'Routines'),
            InkWell(
              onTap: () => Navigator.push(
                  context, SlideUpRoute(page: const HabitsScreen())),
              onTapDown: (_) => HapticFeedback.lightImpact(),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(
                          '$activeHabits',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppThemeColors.text(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Routines',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppThemeColors.text(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$doneToday/$activeHabits done today',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppThemeColors.textTertiary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppThemeColors.textTertiary(context)),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),

            const SizedBox(height: AppLayout.xl),

            _NumberedHead(completedPrograms.isEmpty ? '03' : '04', 'Quests'),
            if (lastTasks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No quests yet.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppThemeColors.textTertiary(context)),
                ),
              )
            else
              ...lastTasks.map((task) => _questRow(context, task)),

            const SizedBox(height: AppLayout.xl),

            _NumberedHead(completedPrograms.isEmpty ? '04' : '05', 'Attributes'),
            if (attributes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Attributes appear as you progress.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppThemeColors.textTertiary(context)),
                ),
              )
            else
              ...attributes.map((a) => _attributeRow(context, a)),

            const SizedBox(height: AppLayout.xl * 2),
          ],
        ),
      ),
    );
  }

  Widget _questRow(BuildContext context, dynamic task) {
    return InkWell(
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const TasksScreen())),
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.text(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              task.state.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: _questStateColor(task.state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _completedRow(Map<String, dynamic> program) {
    final date = _formatDate(program['completedAt'] as String?);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(Icons.check_rounded, size: 18, color: AppColors.success),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              program['title'] as String? ?? '',
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            date,
            softWrap: false,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _attributeRow(BuildContext context, Map<String, dynamic> summary) {
    final key = summary['key'] as String;
    final meta = kAttributes.firstWhere(
      (a) => a.key == key,
      orElse: () => AttrMeta(key, key),
    );
    final level = (summary['level'] as num).toInt();
    final progress = ((summary['progress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0);
    final delta = (summary['delta'] as num?)?.toInt() ?? 0;

    return InkWell(
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const AttributesPage())),
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Padding(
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
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: _hairline,
                valueColor: const AlwaysStoppedAnimation<Color>(_accent),
              ),
            ),
            if (delta != 0) ...[
              const SizedBox(height: 6),
              Text(
                '${delta > 0 ? '+' : ''}$delta% this month',
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: delta > 0
                      ? AppColors.success
                      : AppColors.danger,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _questStateColor(String state) {
    switch (state) {
      case 'Completed':
        return AppColors.success;
      case 'In Progress':
        return _accent;
      case 'Missed':
        return AppColors.danger;
      default:
        return AppThemeColors.textTertiary(context);
    }
  }

  String _formatDate(String? iso) {
    final d = DateTime.tryParse(iso ?? '');
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  List<Widget> _missionRows(BuildContext context, AppState appState, StriveRpg rpg, Map<String, dynamic> program) {
    final id = program['id'] as String;
    final status = program['status'] as String? ?? 'active';
    final adapted = program['adapted'] == true;
    final missions = StriveRpg.missionsOf(id);
    final doneIdx = List<int>.from(program['doneMissionIdx'] as List? ?? []);
    final currentIndex = status == 'active' ? rpg.currentMissionIndex(program) : -1;

    return List<Widget>.generate(missions.length, (i) {
      final title = missions[i]['title'] as String? ?? '';
      final done = doneIdx.contains(i);
      final skipped = adapted && i % 3 == 2 && !done;
      final isCurrent = i == currentIndex;

      TextStyle style = GoogleFonts.poppins(
        fontSize: 13,
        color: skipped
            ? AppThemeColors.textTertiary(context)
            : AppThemeColors.textSecondary(context),
        decoration: done ? TextDecoration.lineThrough : null,
        decorationColor: AppThemeColors.textTertiary(context),
      );

      if (isCurrent) {
        style = GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppThemeColors.text(context),
        );
      }

      final label = skipped ? '$title (skipped)' : title;

      return Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            _missionBadge(
              context,
              index: i,
              done: done,
              skipped: skipped,
              isCurrent: isCurrent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style),
            ),
            if (isCurrent) ...[
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () => _completeMission(appState, id),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(56, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    elevation: 0,
                    side: const BorderSide(color: _accent),
                    shape: const StadiumBorder(),
                  ),
                  child: Text('Done',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _accent)),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _missionBadge(
    BuildContext context, {
    required int index,
    required bool done,
    required bool skipped,
    required bool isCurrent,
  }) {
    final Color bg;
    final Color fg;
    Border? border;
    Widget? child;
    if (isCurrent) {
      bg = _accent;
      fg = Colors.white;
    } else if (done) {
      bg = AppColors.success.withValues(alpha: 0.12);
      fg = AppColors.success;
      child = Icon(Icons.check_rounded, size: 14, color: fg);
    } else {
      bg = Colors.transparent;
      fg = skipped
          ? AppThemeColors.textTertiary(context)
          : AppThemeColors.textSecondary(context);
      border = Border.all(color: AppThemeColors.border(context), width: 1);
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        border: border,
      ),
      alignment: Alignment.center,
      child: child ??
          Text(
            '${index + 1}',
            style: GoogleFonts.poppins(
                fontSize: 11, fontWeight: FontWeight.w600, color: fg),
          ),
    );
  }
}

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;

  const _NumberedHead(this.index, this.title);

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
        ],
      ),
    );
  }
}

class _ProgramRow extends StatelessWidget {
  final Map<String, dynamic> program;
  final StriveRpg rpg;
  final bool isExpanded;
  final VoidCallback onExpand;
  final Function(String) onMissionComplete;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRemove;
  final List<Widget> missionRows;

  const _ProgramRow({
    required this.program,
    required this.rpg,
    required this.isExpanded,
    required this.onExpand,
    required this.onMissionComplete,
    required this.onPause,
    required this.onResume,
    required this.onRemove,
    required this.missionRows,
  });

  @override
  Widget build(BuildContext context) {
    final status = program['status'] as String? ?? 'active';
    final progress = rpg.programProgress(program).clamp(0.0, 1.0);
    final pct = (progress * 100).round();

    final days = (program['days'] as num?)?.toInt() ?? 1;
    final start = DateTime.tryParse(program['startDate'] as String? ?? '');
    final since = start == null ? 0 : DateTime.now().difference(start).inDays;
    final day = (since + 1).clamp(1, days);
    final isActive = status == 'active';
    final statusLine = isActive
        ? 'Day $day of $days'
        : 'Day $day of $days · Paused';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onExpand,
          onTapDown: (_) => HapticFeedback.lightImpact(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: SizedBox(
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 84,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$pct',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: AppThemeColors.text(context),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '%',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppThemeColors.textTertiary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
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
                        const SizedBox(height: 2),
                        Text(
                          statusLine,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppThemeColors.textTertiary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: AppThemeColors.textTertiary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((program['why'] as String? ?? '').isNotEmpty) ...[
                        Text(
                          program['why'] as String,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            height: 1.4,
                            color: AppThemeColors.textSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ...missionRows,
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: InkWell(
                              onTap: status == 'active'
                                  ? onPause
                                  : status == 'paused'
                                      ? onResume
                                      : null,
                              onTapDown: (_) => HapticFeedback.lightImpact(),
                              borderRadius: BorderRadius.circular(12),
                              child: Tooltip(
                                message: status == 'paused' ? 'Resume' : 'Pause',
                                child: Icon(
                                  status == 'paused'
                                      ? Icons.play_arrow_rounded
                                      : Icons.pause_rounded,
                                  size: 20,
                                  color: status == 'active' || status == 'paused'
                                      ? AppThemeColors.text(context)
                                      : AppThemeColors.textTertiary(context),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: InkWell(
                              onTap: onRemove,
                              onTapDown: (_) => HapticFeedback.lightImpact(),
                              borderRadius: BorderRadius.circular(12),
                              child: Tooltip(
                                message: 'Remove program',
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
        Divider(
            height: 1,
            thickness: 1,
            color: isExpanded ? Colors.transparent : _hairline),
      ],
    );
  }
}
