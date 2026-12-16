import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../data/models/habit_model.dart';

class HabitCard extends StatefulWidget {
  final HabitModel habit;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    this.onTap,
    this.onEdit,
    this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.habit.isCompletedToday;

    return GestureDetector(
      onTap: widget.isSelectionMode ? widget.onTap : null,
      onLongPress: widget.onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppThemeColors.card(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: widget.isSelected
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppThemeColors.border(context),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: AppThemeColors.isDark(context) ? 0.22 : 0.045),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            // Selection checkbox or habit icon
            if (widget.isSelectionMode)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppColors.primary
                      : AppThemeColors.surface(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.isSelected
                        ? AppColors.primary
                        : AppThemeColors.border(context),
                    width: 1.5,
                  ),
                ),
                child: widget.isSelected
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 22)
                    : null,
              ).animate(onPlay: (controller) {}).scale(duration: 200.ms)
            else
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.mintEmerald
                      : AppThemeColors.surface(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.mintEmerald.withValues(alpha: 0.4)
                        : AppThemeColors.border(context),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getHabitIcon(widget.habit.icon),
                    size: 24,
                    color: isCompleted
                        ? Colors.white
                        : AppThemeColors.textSecondary(context),
                  ),
                ),
              ),
            const SizedBox(width: 14),

            // Name & Streak
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isCompleted
                          ? AppThemeColors.textSecondary(context)
                          : AppThemeColors.text(context),
                      decoration:
                          isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (widget.habit.currentStreak > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_fire_department_rounded,
                                  size: 13, color: AppColors.warning),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.habit.currentStreak}d',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        widget.habit.frequency,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppThemeColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  _weekStrip(context),
                ],
              ),
            ),

            // XP Badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '+${widget.habit.xpReward} XP',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Edit button (pencil)
            if (!widget.isSelectionMode)
              GestureDetector(
                onTap: widget.onEdit,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppThemeColors.surface(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppThemeColors.border(context),
                      width: 1,
                    ),
                  ),
                  child: Icon(Icons.edit_rounded,
                      color: AppThemeColors.textSecondary(context),
                      size: 18),
                ),
              ),
            const SizedBox(width: 8),

            // Toggle button (checkmark)
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                widget.onToggle();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.mintEmerald
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.mintEmerald
                        : AppThemeColors.textTertiary(context)
                            .withValues(alpha: 0.55),
                    width: 1.8,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 22)
                    : null,
              ),
            ).animate().scale(duration: 200.ms),
          ],
        ),
      ),
    );
  }

  /// Last 7 days as dots, filled when the habit was completed that day.
  /// Read-only: derived from the existing completionHistory dates.
  Widget _weekStrip(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool doneOn(DateTime d) => widget.habit.completionHistory.any(
        (e) => e.year == d.year && e.month == d.month && e.day == d.day);
    return Row(
      children: [
        for (var i = 6; i >= 0; i--) ...[
          if (i < 6) const SizedBox(width: 7),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: doneOn(today.subtract(Duration(days: i)))
                  ? AppColors.success
                  : AppThemeColors.border(context),
              border: i == 0
                  ? Border.all(
                      color: AppColors.success.withValues(alpha: 0.55),
                      width: 1.4)
                  : null,
            ),
          ),
        ],
      ],
    );
  }

  IconData _getHabitIcon(String iconName) {
    switch (iconName) {
      case 'water_drop':
        return Icons.water_drop_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      case 'bedtime':
        return Icons.bedtime_rounded;
      case 'self_improvement':
        return Icons.self_improvement_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'directions_walk':
        return Icons.directions_walk_rounded;
      case 'code':
        return Icons.code_rounded;
      case 'brush':
        return Icons.brush_rounded;
      case 'music_note':
        return Icons.music_note_rounded;
      case 'checkroom':
        return Icons.checkroom_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'spa':
        return Icons.spa_rounded;
      case 'monitor_heart':
        return Icons.monitor_heart_rounded;
      case 'sports_gymnastics':
        return Icons.sports_gymnastics_rounded;
      case 'rocket_launch':
        return Icons.rocket_launch_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'health_and_safety':
        return Icons.health_and_safety_rounded;
      case 'nightlight':
        return Icons.nightlight_rounded;
      case 'wb_sunny':
        return Icons.wb_sunny_rounded;
      case 'pets':
        return Icons.pets_rounded;
      case 'cleaning_services':
        return Icons.cleaning_services_rounded;
      case 'volunteer_activism':
        return Icons.volunteer_activism_rounded;
      case 'shopping_cart':
        return Icons.shopping_cart_rounded;
      case 'computer':
        return Icons.computer_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'camera_alt':
        return Icons.camera_alt_rounded;
      case 'edit_note':
        return Icons.edit_note_rounded;
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      case 'savings':
        return Icons.savings_rounded;
      case 'forest':
        return Icons.forest_rounded;
      case 'park':
        return Icons.park_rounded;
      case 'outdoor_grill':
        return Icons.outdoor_grill_rounded;
      case 'local_cafe':
        return Icons.local_cafe_rounded;
      case 'wine_bar':
        return Icons.wine_bar_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }
}
