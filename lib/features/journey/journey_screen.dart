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

const Color _accent = Color(0xFF145C8A);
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
              'Your journey',
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: AppThemeColors.text(context),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$phase phase'.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: _accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: railFill.clamp(0.0, 1.0)),
              builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 7,
                  backgroundColor: AppThemeColors.border(context),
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
            AppSurface(
              showShadow: true,
              borderRadius: 24,
              padding: const EdgeInsets.all(18),
              onTap: () => Navigator.push(
                  context, SlideUpRoute(page: const HabitsScreen())),
              child: Row(
                children: [
                  Text(
                    '$activeHabits',
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppThemeColors.text(context),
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
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppThemeColors.text(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$doneToday/$activeHabits done today',
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: AppThemeColors.textTertiary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.arrow_forward_rounded,
                        size: 17, color: _accent),
                  ),
                ],
              ),
            ),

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
    final stateColor = _questStateColor(task.state);
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const TasksScreen())),
      child: Row(
        children: [
          Expanded(
            child: Text(
              task.title,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: stateColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              task.state.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: stateColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _completedRow(Map<String, dynamic> program) {
    final date = _formatDate(program['completedAt'] as String?);
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 18, color: AppColors.success),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              program['title'] as String? ?? '',
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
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
              fontWeight: FontWeight.w600,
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

    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: const AttributesPage())),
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppThemeColors.border(context),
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

      final isLast = i == missions.length - 1;
      return Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const SizedBox(height: 16),
                _missionBadge(
                  context,
                  index: i,
                  done: done,
                  skipped: skipped,
                  isCurrent: isCurrent,
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    decoration: BoxDecoration(
                      color: isLast
                          ? Colors.transparent
                          : (done
                              ? AppColors.success.withValues(alpha: 0.35)
                              : AppThemeColors.border(context)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 10),
                child: Text(label,
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style),
              ),
            ),
            if (isCurrent) ...[
              const SizedBox(width: 8),
              Align(
                alignment: Alignment.center,
                child: SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: () => _completeMission(appState, id),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(64, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    elevation: 0,
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: Text('Done',
                      style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
                ),
              ),
            ],
          ],
          ),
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

    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onExpand,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '$pct%',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1,
                    color: _accent,
                  ),
                ),
                const SizedBox(width: 14),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppThemeColors.text(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        statusLine,
                        softWrap: true,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: AppThemeColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: _accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppThemeColors.border(context),
              valueColor: const AlwaysStoppedAnimation<Color>(_accent),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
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
                            Tooltip(
                              message: status == 'paused' ? 'Resume' : 'Pause',
                              child: GestureDetector(
                                onTap: status == 'active'
                                    ? onPause
                                    : status == 'paused'
                                        ? onResume
                                        : null,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppThemeColors.border(context)
                                        .withValues(alpha: 0.45),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    status == 'paused'
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_rounded,
                                    size: 20,
                                    color: AppThemeColors.text(context),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Tooltip(
                              message: 'Remove program',
                              child: GestureDetector(
                                onTap: onRemove,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.danger
                                        .withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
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
        ],
      ),
    );
  }
}
