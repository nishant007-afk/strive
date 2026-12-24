import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class LifeScorePage extends StatelessWidget {
  const LifeScorePage({super.key});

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
        title: Text('Life Score',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
          final discipline =
              (appState.habitCompletionRate * 100).clamp(0, 100).toInt();
          final productivity =
              (appState.dailyProgress * 100).clamp(0, 100).toInt();
          final consistency =
              ((user?.currentStreak ?? 0) * 3.5).clamp(0, 100).toInt();
          final totalHabits = appState.habits.where((h) => h.isActive).length;
          final health = totalHabits > 0
              ? (appState.activeHabitsCompletedToday / totalHabits * 100)
                  .clamp(0, 100)
                  .toInt()
              : 50;
          final learning = (totalHabits * 8).clamp(0, 100).toInt();
          final recovery = ((user?.currentStreak ?? 0) > 3 ? 80 : 40);
          final score = ((discipline +
                      productivity +
                      consistency +
                      health +
                      learning +
                      recovery) /
                  6)
              .clamp(0, 100)
              .toInt();

          Color scoreColor;
          String label;
          if (score >= 80) {
            scoreColor = AppColors.success;
            label = 'Excellent';
          } else if (score >= 60) {
            scoreColor = AppColors.primary;
            label = 'Good';
          } else if (score >= 40) {
            scoreColor = AppColors.warning;
            label = 'Fair';
          } else {
            scoreColor = AppColors.danger;
            label = 'Needs Work';
          }

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              // Score circle
              Center(
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(fit: StackFit.expand, children: [
                    CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 8,
                        backgroundColor: AppThemeColors.border(context),
                        valueColor: AlwaysStoppedAnimation(scoreColor)),
                    Center(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          Text('$score',
                              style: GoogleFonts.manrope(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w700,
                                  color: scoreColor)),
                          Text(label,
                              style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  color: scoreColor,
                                  fontWeight: FontWeight.w500)),
                        ])),
                  ]),
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              const SectionTitle('Category Breakdown',
                  padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              ...<Widget>[
                _buildCategoryRow(context, 'Discipline', discipline,
                    AppColors.primary, 'Habit completion rate'),
                const AppDivider(inset: false),
                _buildCategoryRow(context, 'Health', health, AppColors.primary,
                    'Active habits completed'),
                const AppDivider(inset: false),
                _buildCategoryRow(context, 'Learning', learning,
                    AppColors.primary, 'Active habits keeping you growing'),
                const AppDivider(inset: false),
                _buildCategoryRow(context, 'Productivity', productivity,
                    AppColors.primary, 'Task completion rate'),
                const AppDivider(inset: false),
                _buildCategoryRow(context, 'Consistency', consistency,
                    AppColors.accent, 'Streak length'),
                const AppDivider(inset: false),
                _buildCategoryRow(context, 'Recovery', recovery,
                    AppColors.primary, 'Getting back on track'),
              ],
              const SizedBox(height: AppLayout.xl),

              // Why explanation
              Container(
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
                    Text('Why is my score $score?',
                        style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 8),
                    Text(
                      score >= 70
                          ? 'Most categories are holding. Keep the current routine.'
                          : score >= 40
                              ? 'Some categories are dragging. Pick the lowest one and work only on that.'
                              : 'Start with one task and one habit today, then build from there.',
                      style: GoogleFonts.manrope(
                          fontSize: 13,
                          color: AppThemeColors.textSecondary(context),
                          height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context, String label, int value,
      Color color, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label,
                style: GoogleFonts.manrope(
                    fontSize: 14, fontWeight: FontWeight.w600, color: color)),
            Text('$value/100',
                style: GoogleFonts.manrope(
                    fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ]),
          const SizedBox(height: 4),
          Text(description,
              style: GoogleFonts.manrope(
                  fontSize: 13, color: AppThemeColors.textTertiary(context))),
          const SizedBox(height: 6),
          ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: value / 100,
                  backgroundColor: AppThemeColors.border(context),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6)),
        ],
      ),
    );
  }
}
