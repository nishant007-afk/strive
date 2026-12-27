import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

import '../onboarding_widgets.dart';
import 'package:strive/core/theme/app_layout.dart';

/// Step 4: program preview. Summarizes every choice made in the previous
/// steps before Coach builds the path (the analyzing/results screens that
/// follow remain in the parent flow).
class PreviewStep extends StatelessWidget {
  final String name;
  final String? studentStatus;
  final List<String> focusAreas;
  final int strugglesCount;
  final List<Map<String, String>> interests;
  final Map<String, dynamic> baselines;
  final List<String> goals;

  const PreviewStep({
    super.key,
    required this.name,
    required this.studentStatus,
    required this.focusAreas,
    required this.strugglesCount,
    required this.interests,
    required this.baselines,
    required this.goals,
  });

  String get _initials {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return '?';
    final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Widget _stat(BuildContext context, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppThemeColors.card(context),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppThemeColors.border(context)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String label, IconData icon, Widget child) {
    return OnboardingPanel(
      children: [
        OnboardingSectionTitle(label: label, icon: icon),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _chipList(BuildContext context, List<String> values, String empty) {
    if (values.isEmpty) {
      return Text(
        empty,
        style: GoogleFonts.manrope(
            fontSize: 12.5, color: AppThemeColors.textSecondary(context)),
      );
    }
    return OnboardingChipGrid(
      children: [
        for (final value in values)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: AppThemeColors.border(context).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final interestTitles = interests
        .map((i) => i['title'] ?? '')
        .where((t) => t.isNotEmpty)
        .toList();
    return OnboardingScrollable([
      const OnboardingEyebrow('Step 04 · Preview'),
      const SizedBox(height: 14),
      const OnboardingHeadline('Your path,\nat a glance.'),
      const SizedBox(height: 12),
      const OnboardingHelper(
          'Coach builds your journey from this. Everything stays editable in Explore.'),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppThemeColors.card(context),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppThemeColors.border(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials,
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'You' : name,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppThemeColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    studentStatus ?? 'Not a student',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const OnboardingIconBadge(icon: Icons.verified_rounded),
          ],
        ),
      ).animate().fadeIn(delay: 80.ms),
      const SizedBox(height: 12),
      Row(
        children: [
          _stat(context, '${focusAreas.length}', 'Focus'),
          const SizedBox(width: 10),
          _stat(context, '${interests.length}', 'Interests'),
          const SizedBox(width: 10),
          _stat(context, '${goals.length}', 'Goals'),
        ],
      ).animate().fadeIn(delay: 140.ms),
      const SizedBox(height: 12),
      _section(
        'Focus areas',
        Icons.track_changes_rounded,
        _chipList(context, focusAreas, 'None picked'),
      ),
      const SizedBox(height: 12),
      _section(
        'Struggles',
        Icons.bolt_rounded,
        Text(
          strugglesCount == 1
              ? '1 challenge picked to work on'
              : '$strugglesCount challenges picked to work on',
          style: GoogleFonts.manrope(
              fontSize: 12.5, color: AppThemeColors.text(context)),
        ),
      ),
      const SizedBox(height: 12),
      _section(
        'Interests',
        Icons.auto_awesome_rounded,
        _chipList(context, interestTitles, 'None picked'),
      ),
      const SizedBox(height: 12),
      _section(
        'Goals',
        Icons.flag_rounded,
        _chipList(context, goals, 'None picked'),
      ),
      const SizedBox(height: 12),
      _section(
        'Starting point',
        Icons.speed_rounded,
        Column(
          children: [
            for (final entry in baselines.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          color: AppThemeColors.textSecondary(context),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        '${entry.value}',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}
