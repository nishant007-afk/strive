import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

class StreakWidget extends StatelessWidget {
  final int streak;

  const StreakWidget({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: streak > 0
                    ? AppColors.warning
                    : AppThemeColors.textTertiary(context),
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Streak',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$streak days',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: streak > 0
                  ? AppThemeColors.text(context)
                  : AppThemeColors.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }
}
