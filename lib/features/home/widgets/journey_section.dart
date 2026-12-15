import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/strive_rpg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';

/// Active-journey card for the Today screen in the DailyFlutterUI style:
/// white soft-shadow card, bold title, large percent, pill progress bar.
class JourneySection extends StatelessWidget {
  final Map<String, dynamic>? program;
  final StriveRpg rpg;
  final VoidCallback onTap;

  const JourneySection({
    super.key,
    required this.program,
    required this.rpg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final current = program;
    if (current == null) {
      return AppSurface(
        showShadow: true,
        borderRadius: 24,
        padding: const EdgeInsets.all(20),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No active journey',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Start a program in Explore.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 18, color: AppColors.primary),
            ),
          ],
        ),
      ).animate(delay: 260.ms).fadeIn(duration: 420.ms).slideY(
            begin: 0.12,
            end: 0,
            duration: 420.ms,
            curve: Curves.easeOut,
          );
    }

    final progress = rpg.programProgress(current).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final phase =
        progress < 0.34 ? 'Foundation' : (progress < 0.67 ? 'Build' : 'Master');
    final totalMissions = StriveRpg.missionsOf(current['id'] as String).length;
    final doneMissions = (current['doneMissionIdx'] as List).length;

    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  current['title'] as String? ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  height: 1.0,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppThemeColors.border(context),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                phase.toUpperCase(),
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppThemeColors.textTertiary(context),
                ),
              ),
              const Spacer(),
              Text(
                '$doneMissions/$totalMissions DONE',
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppThemeColors.textTertiary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 280.ms).fadeIn(duration: 420.ms).slideY(
          begin: 0.12,
          end: 0,
          duration: 420.ms,
          curve: Curves.easeOut,
        );
  }
}
