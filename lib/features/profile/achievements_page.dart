import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';

const Color _accent = Color(0xFF145C8A);

class AchievementTile extends StatelessWidget {
  final AchievementData achievement;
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
    final tint = achievement.unlocked
        ? achievement.color
        : AppThemeColors.textTertiary(context);
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: achievement.unlocked ? 0.14 : 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              achievement.unlocked ? achievement.icon : Icons.lock_rounded,
              size: 22,
              color: tint,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    color: AppThemeColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (achievement.unlocked)
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  size: 16, color: AppColors.success),
            )
          else if (showDetail)
            Icon(Icons.arrow_forward_rounded,
                size: 18, color: AppThemeColors.textTertiary(context)),
        ],
      ),
    );
  }
}

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final achievements = buildAchievementList(appState);
        final unlocked = achievements.where((a) => a.unlocked).length;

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
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 1),
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 40, minHeight: 40),
                  icon: Icon(Icons.arrow_back_ios_new_rounded,
                      size: 17, color: AppThemeColors.text(context)),
                ),
              ),
            ),
            title: Text('Achievements', style: AppType.h1(context)),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontal,
                vertical: AppLayout.pageVertical),
            children: [
              AppSurface(
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: achievements.isEmpty
                                ? 0
                                : unlocked / achievements.length,
                            strokeWidth: 5,
                            backgroundColor: AppThemeColors.border(context),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(_accent),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$unlocked',
                                  style: GoogleFonts.manrope(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppThemeColors.text(context)),
                                ),
                                Text(
                                  '/ ${achievements.length}',
                                  softWrap: false,
                                  maxLines: 1,
                                  style: GoogleFonts.manrope(
                                      fontSize: 11,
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
                              style: GoogleFonts.manrope(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppThemeColors.text(context))),
                          const SizedBox(height: 4),
                          Text('$unlocked of ${achievements.length} unlocked',
                              softWrap: true,
                              style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  color:
                                      AppThemeColors.textSecondary(context))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Column(
                children: [
                  for (var i = 0; i < achievements.length; i++) ...[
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
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: achievements[i]
                                        .color
                                        .withValues(alpha: 0.1),
                                  ),
                                  child: Icon(
                                    achievements[i].icon,
                                    size: 32,
                                    color: achievements[i].color,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(achievements[i].title,
                                    softWrap: true,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppThemeColors.text(
                                            dialogContext))),
                                const SizedBox(height: 8),
                                Text(achievements[i].description,
                                    softWrap: true,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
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
                                      style: GoogleFonts.manrope(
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
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.pill),
                                      ),
                                    ),
                                    child: Text(
                                      'Done',
                                      style: GoogleFonts.manrope(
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

class AchievementData {
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;
  final Color color;

  const AchievementData(
      this.icon, this.title, this.description, this.unlocked, this.color);
}

List<AchievementData> buildAchievementList(AppState appState) {
  final user = appState.currentUser;
  final streak = user?.currentStreak ?? 0;
  final longest = user?.longestStreak ?? 0;
  final tasks = user?.totalTasksCompleted ?? 0;
  final habits = user?.totalHabitsCompleted ?? 0;
  final level = user?.level ?? 1;
  final rpg = appState.rpg;

  return [
    AchievementData(Icons.task_alt_rounded, 'First Quest',
        'Complete your first quest', tasks >= 1, AppColors.success),
    AchievementData(Icons.local_fire_department_rounded, 'Warm Up',
        'Reach a 3-day streak', streak >= 3, AppColors.warning),
    AchievementData(Icons.local_fire_department_rounded, 'On Fire',
        'Reach a 7-day streak', streak >= 7, AppColors.warning),
    AchievementData(Icons.loop_rounded, 'Habit Builder', 'Complete 50 habits',
        habits >= 50, _accent),
    AchievementData(Icons.fitness_center_rounded, 'Fitness Start',
        'Complete 10 habits', habits >= 10, AppColors.danger),
    AchievementData(Icons.workspace_premium_rounded, 'Dedicated',
        'Reach a 30-day streak', streak >= 30, AppColors.accent),
    AchievementData(Icons.task_alt_rounded, 'Finisher', 'Complete 100 quests',
        tasks >= 100, AppColors.secondary),
    AchievementData(Icons.emoji_events_rounded, 'Champion',
        'Complete 50 quests', tasks >= 50, AppColors.accent),
    AchievementData(Icons.trending_up_rounded, 'Level Up', 'Reach level 5',
        level >= 5, _accent),
    AchievementData(Icons.military_tech_rounded, 'Legend',
        'Reach a 100-day streak', streak >= 100, AppColors.danger),
    AchievementData(
        Icons.rocket_launch_rounded,
        'First Program',
        'Finish a full program',
        rpg.programs.any((p) => p['completedAt'] != null),
        _accent),
    AchievementData(Icons.workspace_premium_rounded, 'Rank Up',
        'Reach level 10', level >= 10, AppColors.secondary),
    AchievementData(
        Icons.psychology_rounded,
        'Confidence Builder',
        'Earn 300 confidence XP',
        rpg.attrXp('confidence') >= 300,
        AppColors.info),
    AchievementData(
        Icons.school_rounded,
        'Academic Comeback',
        'Earn 300 academics XP',
        rpg.attrXp('academics') >= 300,
        AppColors.study),
    AchievementData(
        Icons.phone_iphone_rounded,
        'Digital Reset',
        'Earn 300 digital control XP',
        rpg.attrXp('digital') >= 300,
        AppColors.danger),
    AchievementData(Icons.event_available_rounded, '30 Day Discipline',
        'Log a 30-day best streak', longest >= 30, AppColors.discipline),
    AchievementData(Icons.flag_rounded, '100 Day Journey',
        'Log a 100-day best streak', longest >= 100, AppColors.accent),
  ];
}
