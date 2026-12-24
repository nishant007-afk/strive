import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class YearReviewScreen extends StatelessWidget {
  const YearReviewScreen({super.key});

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
        title: Text('My Year',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
          final name = user?.name.trim();
          final totalTasks = user?.totalTasksCompleted ?? 0;
          final totalHabits = user?.totalHabitsCompleted ?? 0;
          final streak = user?.currentStreak ?? 0;
          final level = user?.level ?? 1;

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              // Header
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
                  children: [
                    Text('${DateTime.now().year}',
                        style: GoogleFonts.manrope(
                            fontSize: 42,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    Text('Your year in review',
                        style: GoogleFonts.manrope(
                            fontSize: 16,
                            color: AppThemeColors.textSecondary(context))),
                    if (name != null && name.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(name,
                          style: GoogleFonts.manrope(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppThemeColors.text(context))),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              // Stats grid
              const SectionTitle('Your Numbers', padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  _buildStatTile(context, 'Tasks Done', '$totalTasks',
                      Icons.task_alt_rounded, AppColors.primary),
                  _buildStatTile(context, 'Habits Done', '$totalHabits',
                      Icons.loop_rounded, AppColors.primary),
                  _buildStatTile(context, 'Current Streak', '$streak days',
                      Icons.local_fire_department_rounded, AppColors.accent),
                  _buildStatTile(context, 'Level', '$level',
                      Icons.workspace_premium_rounded, AppColors.primary),
                  _buildStatTile(context, 'Coins', '${user?.coins ?? 0}',
                      Icons.monetization_on_rounded, AppColors.primary),
                ],
              ),
              const SizedBox(height: AppLayout.xl),

              // Summary
              const SectionTitle('Summary', padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'You completed $totalTasks tasks and $totalHabits habit check-ins. Current streak: $streak days. Level $level.',
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: AppThemeColors.text(context),
                      height: 1.5),
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              const SectionTitle('What to Focus On Next',
                  padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeColors.card(context),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 0.5),
                ),
                child: Text(
                  totalTasks < 10
                      ? 'Add a few tasks you actually want to finish, and keep one habit running.'
                      : streak < 7
                          ? 'You have the tasks down. The next step is showing up daily — aim for a 7-day streak.'
                          : 'Streak is solid. Try a harder challenge and check Analytics weekly.',
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: AppThemeColors.text(context),
                      height: 1.5),
                ),
              ),
              const SizedBox(height: AppLayout.xxl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatTile(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: GoogleFonts.manrope(
                  fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context))),
        ],
      ),
    );
  }
}
