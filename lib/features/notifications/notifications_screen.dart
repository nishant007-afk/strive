import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/daily_switch.dart';
import 'notification_detail_screen.dart';

const Color _accent = Color(0xFF145C8A);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> _notifications = [];
  bool _cleared = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      appState.markNotificationsRead();
      setState(() {
        if (appState.notificationsCleared) {
          _notifications = [];
          _cleared = true;
        } else {
          _notifications = _buildNotifications(appState);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppThemeColors.text(context)),
        ),
        title: Text('Notifications',
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
        actions: [
          if (_notifications.isNotEmpty && !_cleared)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: _accent.withValues(alpha: 0.10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999)),
                ),
                onPressed: () {
                  setState(() {
                    _notifications.clear();
                    _cleared = true;
                  });
                  final appState = context.read<AppState>();
                  appState.notificationsCleared = true;
                  appState.clearNotifications();
                  appState.notifyListeners();
                },
                child: Text('Clear all',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _accent)),
              ),
            ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              const _NumberedHead('01', 'Today'),
              if (_notifications.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.notifications_none_rounded,
                            size: 32, color: _accent),
                      ),
                      const SizedBox(height: 16),
                      Text("You're all caught up",
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: AppThemeColors.text(context))),
                      const SizedBox(height: 6),
                      Text('Nothing needs you right now. Go build something.',
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              height: 1.5,
                              color: AppThemeColors.textTertiary(context))),
                    ],
                  ),
                ).animate().fadeIn(duration: 450.ms)
              else
                ..._buildNotificationItems(),
              const SizedBox(height: AppLayout.xxl),

              const _NumberedHead('02', 'Preferences'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    _ToggleRow(
                      title: 'Push Notifications',
                      subtitle: 'The essentials only. Nothing noisy.',
                      value: appState.pushNotifications,
                      onChanged: (v) => appState.setPushNotifications(v),
                    ),
                    Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
                    _ToggleRow(
                      title: 'Habit Reminders',
                      subtitle: 'Your routines, nudged at the right moment.',
                      value: appState.habitReminders,
                      onChanged: (v) => appState.setHabitReminders(v),
                    ),
                    Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
                    _ToggleRow(
                      title: 'Daily Motivation',
                      subtitle: 'A short push when momentum dips.',
                      value: appState.dailyMotivation,
                      onChanged: (v) => appState.setDailyMotivation(v),
                    ),
                    Divider(height: 1, thickness: 1, color: AppThemeColors.border(context)),
                    _ToggleRow(
                      title: 'Insights',
                      subtitle: 'Patterns your Coach spots in your week.',
                      value: appState.aiInsights,
                      onChanged: (v) => appState.setAiInsights(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppLayout.xl),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildNotificationItems() {
    return _notifications.map(_buildNotificationRow).toList();
  }

  List<Map<String, dynamic>> _buildNotifications(AppState appState) {
    final items = <Map<String, dynamic>>[];
    final rpg = appState.rpg;
    final user = appState.currentUser;

    // 1 Program Milestone: any active program at or past 25 percent.
    for (final p in rpg.activePrograms) {
      final pct = (rpg.programProgress(p) * 100).round();
      if (pct < 25) continue;
      final title = p['title'] as String;
      var full = '$title is $pct% done.';
      final mi = rpg.currentMissionIndex(p);
      if (mi >= 0) {
        final m = StriveRpg.missionsOf(p['id'] as String)[mi];
        full = '$title is $pct% done.\n\nNext mission: ${m['title']} (+${m['xp']} XP).';
      }
      items.add({
        'icon': Icons.emoji_events_rounded,
        'color': AppColors.accent,
        'title': 'Program Milestone',
        'summary': '$title is $pct% done.',
        'full': full,
        'time': 'Today',
        'unread': true,
      });
      break;
    }

    // 2 Academic Deadline: nearest exam within 14 days.
    Map<String, dynamic>? nearestExam;
    var nearestDays = 9999;
    for (final e in ((rpg.academics['exams'] as List?) ?? [])) {
      final exam = Map<String, dynamic>.from(e as Map);
      final d = DateTime.tryParse((exam['dateIso'] ?? '') as String? ?? '');
      if (d == null) continue;
      final days = d.difference(DateTime.now()).inDays;
      if (days >= 0 && days <= 14 && days < nearestDays) {
        nearestDays = days;
        nearestExam = exam;
      }
    }
    if (nearestExam != null) {
      final name = nearestExam['name']?.toString() ?? '';
      items.add({
        'icon': Icons.event_rounded,
        'color': AppColors.danger,
        'title': 'Academic Deadline',
        'summary': '$name in $nearestDays days.',
        'full':
            '$name in $nearestDays days.\nSubject: ${nearestExam['subject']?.toString() ?? ''}.',
        'time': 'Today',
        'unread': true,
      });
    }

    // 3 Achievement Watch: streak of 7 or more.
    final streak = user?.currentStreak ?? 0;
    if (streak >= 7) {
      items.add({
        'icon': Icons.workspace_premium_rounded,
        'color': AppColors.warning,
        'title': 'Achievement Watch',
        'summary': '$streak day streak active.',
        'full': '$streak day streak active.',
        'time': 'Today',
        'unread': true,
      });
    }

    // 4 Weekly Review: Mondays only.
    if (DateTime.now().weekday == DateTime.monday) {
      items.add({
        'icon': Icons.insights_rounded,
        'color': AppColors.info,
        'title': 'Weekly Review',
        'summary': 'Weekly Review is ready.',
        'full':
            'Weekly Review is ready.\n\nThis week: ${rpg.weekXp()} XP. Last week: ${rpg.prevWeekXp()} XP.',
        'time': 'Today',
        'unread': true,
      });
    }

    // 5 Recommendation: overdue tasks or exam soon with no recent study.
    final overdue = appState.pendingTasks.where((t) => t.isOverdue).toList();
    if (overdue.isNotEmpty) {
      items.add({
        'icon': Icons.lightbulb_rounded,
        'color': AppColors.secondary,
        'title': 'Recommendation',
        'summary': '${overdue.length} tasks overdue. Start with the oldest.',
        'full':
            '${overdue.length} tasks overdue.\n\nOldest: ${overdue.first.title}.',
        'time': 'Now',
        'unread': true,
      });
    } else if (nearestExam != null && _noRecentAcademicXp(appState)) {
      items.add({
        'icon': Icons.lightbulb_rounded,
        'color': AppColors.secondary,
        'title': 'Recommendation',
        'summary': 'Exam ahead and no study logged this week.',
        'full':
            'An exam is within 14 days and no academics XP was logged in the last 7 days.',
        'time': 'Now',
        'unread': true,
      });
    }

    return items;
  }

  bool _noRecentAcademicXp(AppState appState) {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    for (final e in appState.rpg.xpEvents) {
      if ((e['attr'] ?? '') != 'academics') continue;
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t != null && t.isAfter(cutoff)) return false;
    }
    return true;
  }

  Widget _buildNotificationRow(Map<String, dynamic> item) {
    final color = item['color'] as Color? ?? _accent;
    final icon = item['icon'] as IconData? ?? Icons.notifications_outlined;
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.push(
          context, SlideUpRoute(page: NotificationDetailScreen(item: item))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item['title'],
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppThemeColors.text(context))),
                    ),
                    if (item['unread'] == true)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(item['summary'],
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AppThemeColors.textSecondary(context),
                        height: 1.4)),
                const SizedBox(height: 6),
                Text(item['time'],
                    softWrap: false,
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_rounded,
              size: 18, color: AppThemeColors.textTertiary(context)),
        ],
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

class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 2),
                Text(subtitle,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          DailySwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
