import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../onboarding_widgets.dart';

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

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: kOnboardingCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kOnboardingBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kOnboardingText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: kOnboardingSub,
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

  Widget _chipList(List<String> values, String empty) {
    if (values.isEmpty) {
      return Text(
        empty,
        style: GoogleFonts.poppins(fontSize: 12.5, color: kOnboardingSub),
      );
    }
    return OnboardingChipGrid(
      children: [
        for (final value in values)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: kOnboardingBorder.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: kOnboardingText,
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
          color: kOnboardingCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kOnboardingBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: kOnboardingAccent,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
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
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: kOnboardingText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    studentStatus ?? 'Not a student',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: kOnboardingSub,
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
          _stat('${focusAreas.length}', 'Focus'),
          const SizedBox(width: 10),
          _stat('${interests.length}', 'Interests'),
          const SizedBox(width: 10),
          _stat('${goals.length}', 'Goals'),
        ],
      ).animate().fadeIn(delay: 140.ms),
      const SizedBox(height: 12),
      _section(
        'Focus areas',
        Icons.track_changes_rounded,
        _chipList(focusAreas, 'None picked'),
      ),
      const SizedBox(height: 12),
      _section(
        'Struggles',
        Icons.bolt_rounded,
        Text(
          strugglesCount == 1
              ? '1 challenge picked to work on'
              : '$strugglesCount challenges picked to work on',
          style: GoogleFonts.poppins(fontSize: 12.5, color: kOnboardingText),
        ),
      ),
      const SizedBox(height: 12),
      _section(
        'Interests',
        Icons.auto_awesome_rounded,
        _chipList(interestTitles, 'None picked'),
      ),
      const SizedBox(height: 12),
      _section(
        'Goals',
        Icons.flag_rounded,
        _chipList(goals, 'None picked'),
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
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: kOnboardingSub,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: kOnboardingAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '${entry.value}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kOnboardingAccentBright,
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
