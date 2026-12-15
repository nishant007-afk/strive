import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/strive_rpg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';

/// Active-journey card for the Today screen: a filled journey with
/// progress, or an empty state prompting to pick a program in Explore.
/// Tap handling is supplied by the parent ([onTap]).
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
        padding: const EdgeInsets.all(18),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NO ACTIVE JOURNEY',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick up where you left off. Start a program in Explore.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.4,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppThemeColors.textTertiary(context)),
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
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  current['title'] as String? ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                softWrap: true,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppThemeColors.border(context),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                phase.toUpperCase(),
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppThemeColors.textTertiary(context),
                ),
              ),
              const Spacer(),
              Text(
                '$doneMissions/$totalMissions DONE',
                softWrap: true,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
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
