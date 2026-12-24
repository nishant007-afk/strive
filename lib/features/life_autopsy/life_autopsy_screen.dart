import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class LifeAutopsyScreen extends StatelessWidget {
  const LifeAutopsyScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: Text('Your Week',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
          final completedTasks = appState.completedTasks.length;
          final pendingTasks = appState.pendingTasks.length;
          final totalTasks = completedTasks + pendingTasks;
          final habitsDone = appState.activeHabitsCompletedToday;
          final totalHabits = appState.habits.where((h) => h.isActive).length;
          final streak = user?.currentStreak ?? 0;

          final hasData = totalTasks > 0 || totalHabits > 0;
          final children = <Widget>[
            // Week summary
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Week Summary',
                      padding: EdgeInsets.zero),
                  const SizedBox(height: AppLayout.md),
                  _buildWeekRow(
                      context,
                      'Tasks Completed',
                      '$completedTasks/$totalTasks',
                      totalTasks > 0 ? completedTasks / totalTasks : 0,
                      AppColors.primary),
                  const SizedBox(height: 10),
                  _buildWeekRow(
                      context,
                      'Habits Maintained',
                      '$habitsDone/$totalHabits',
                      totalHabits > 0 ? habitsDone / totalHabits : 0,
                      AppColors.primary),
                  const SizedBox(height: 10),
                  _buildWeekRow(context, 'Streak', '$streak days',
                      (streak / 30).clamp(0.0, 1.0), AppColors.accent),
                ],
              ),
            ),
          ];

          void addSection(String title, List<String> items) {
            if (items.isEmpty) return;
            children
              ..add(const SizedBox(height: AppLayout.xl))
              ..add(_buildSection(context, title, items));
          }

          addSection('What Went Well', [
            if (completedTasks > 0)
              'Completed $completedTasks tasks this week',
            if (habitsDone > 0) 'Maintained $habitsDone habits today',
            if (streak > 3) 'Keeping a $streak-day streak alive',
          ]);
          addSection('What Went Wrong', [
            if (pendingTasks > completedTasks)
              'Postponed more tasks than completed',
            if (habitsDone < totalHabits && totalHabits > 0)
              'Missed ${totalHabits - habitsDone} habits',
            if (streak == 0) 'No active streak',
            if (completedTasks == 0 && totalTasks > 0) 'No tasks completed',
          ]);
          addSection('Patterns Detected', [
            if (pendingTasks > 5) 'High task backlog accumulating',
            if (totalHabits > 8) 'Too many habits may reduce completion rate',
          ]);

          if (hasData) {
            children.add(const SizedBox(height: AppLayout.xl));
            children.add(Row(
              children: [
                Expanded(
                    child: _buildMiniCard(
                        context,
                        'Biggest Strength',
                        AppColors.success,
                        Icons.star_rounded,
                        _strength(completedTasks, habitsDone))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildMiniCard(
                        context,
                        'Biggest Weakness',
                        AppColors.danger,
                        Icons.warning_rounded,
                        _weakness(pendingTasks, completedTasks, totalHabits,
                            habitsDone, streak))),
              ],
            ));
            children.add(const SizedBox(height: AppLayout.xl));
            children.add(Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppThemeColors.card(context),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: AppThemeColors.border(context), width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('One Thing to Fix',
                      padding: EdgeInsets.zero),
                  const SizedBox(height: AppLayout.md),
                  Text(
                    streak < 3
                        ? 'Protect one habit every day until the streak holds.'
                        : pendingTasks > completedTasks
                            ? 'Finish pending tasks before adding new ones.'
                            : 'Add one challenge to keep the week interesting.',
                    style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: AppThemeColors.text(context),
                        height: 1.5),
                  ),
                ],
              ),
            ));
          }

          return ListView(
            padding: AppLayout.pagePadding,
            children: children,
          );
        },
      ),
    );
  }

  String _strength(int completedTasks, int habitsDone) {
    if (completedTasks > 0 && completedTasks >= habitsDone) {
      return 'Task completion';
    }
    if (habitsDone > 0) return 'Habit consistency';
    return 'Nothing yet';
  }

  String _weakness(int pendingTasks, int completedTasks, int totalHabits,
      int habitsDone, int streak) {
    if (totalHabits > habitsDone) return 'Missed habits';
    if (pendingTasks > completedTasks) return 'Task procrastination';
    if (streak == 0) return 'No active streak';
    return 'None this week';
  }

  Widget _buildWeekRow(BuildContext context, String label, String value,
      double progress, Color color) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(label,
                    style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: AppThemeColors.textSecondary(context))),
                Text(value,
                    style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppThemeColors.border(context),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, String title, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title, padding: EdgeInsets.zero),
          const SizedBox(height: AppLayout.md),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(item,
                    style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: AppThemeColors.textSecondary(context))),
              )),
        ],
      ),
    );
  }

  Widget _buildMiniCard(BuildContext context, String title, Color color,
      IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(title,
              style: GoogleFonts.manrope(
                  fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 4),
          Text(text,
              style: GoogleFonts.manrope(
                  fontSize: 12, color: AppThemeColors.textSecondary(context))),
        ],
      ),
    );
  }
}
