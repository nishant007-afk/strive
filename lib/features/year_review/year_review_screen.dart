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
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppThemeColors.text(context)),
        ),
        title: Text('My Year', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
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
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppThemeColors.border(context), width: 0.5),
                ),
                child: Column(
                  children: [
                    Text('${DateTime.now().year}', style: GoogleFonts.poppins(fontSize: 42, fontWeight: FontWeight.w800, color: AppColors.primary)),
                    Text('Your Year in Review', style: GoogleFonts.poppins(fontSize: 16, color: AppThemeColors.textSecondary(context))),
                    const SizedBox(height: 8),
                    Text('${user?.name ?? 'Champion'}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppThemeColors.text(context))),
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
                  _buildStatTile('Tasks Done', '$totalTasks', Icons.task_alt_rounded, AppColors.primary),
                  _buildStatTile('Habits Done', '$totalHabits', Icons.loop_rounded, AppColors.success),
                  _buildStatTile('Current Streak', '$streak days', Icons.local_fire_department_rounded, AppColors.warning),
                  _buildStatTile('Level', '$level', Icons.workspace_premium_rounded, AppColors.accent),
                  _buildStatTile('Coins', '${user?.coins ?? 0}', Icons.monetization_on_rounded, AppColors.warning),
                ],
              ),
              const SizedBox(height: AppLayout.xl),

              // AI Summary
              const SectionTitle('Your Biggest Transformation', padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  totalTasks > 10
                      ? 'You went from having no tasks to completing $totalTasks tasks. Your discipline has grown significantly.'
                      : 'You just started your journey. Every great achievement begins with a single step. You have taken yours.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppThemeColors.text(context), height: 1.5),
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              const SectionTitle('Your Biggest Lesson', padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  streak > 7
                      ? 'Consistency is your superpower. A $streak-day streak shows real commitment.'
                      : 'Building streaks is hard but worth it. Even 3 days of consistency builds momentum.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppThemeColors.text(context), height: 1.5),
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              const SectionTitle('What to Focus On Next', padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeColors.card(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppThemeColors.border(context), width: 0.5),
                ),
                child: Text(
                  totalTasks < 10
                      ? 'Stick to consistent habits and set aside time each week to review your progress. Small actions compound into big results.'
                      : streak < 7
                          ? 'Focus on building a 7-day streak. Small daily actions compound into big results.'
                          : 'Consistency compounds. Keep the streak logic working for you. Add new challenges and track your analytics for deeper insights.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppThemeColors.text(context), height: 1.5),
                ),
              ),
              const SizedBox(height: AppLayout.xxl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: color)),
        ],
      ),
    );
  }
}


