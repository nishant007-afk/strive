import 'package:flutter/material.dart';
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OnboardingLabel(label),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kOnboardingText,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interestTitles = interests
        .map((i) => i['title'] ?? '')
        .where((t) => t.isNotEmpty)
        .join(', ');
    final baselineText = baselines.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(' · ');
    return OnboardingScrollable([
      const OnboardingHeadline('Your path at a glance'),
      const SizedBox(height: 16),
      const OnboardingHelper(
          'Coach builds your journey from this. You can change everything later in Explore.'),
      const SizedBox(height: 32),
      _row('Name', name.isEmpty ? 'Not set' : name),
      _row('Status', studentStatus ?? 'Not set'),
      _row('Focus areas', focusAreas.join(', ')),
      _row('Struggles picked', '$strugglesCount'),
      _row('Interests', interestTitles.isEmpty ? 'None picked' : interestTitles),
      _row('Goals', goals.join(', ')),
      _row('Starting point', baselineText.isEmpty ? 'Not set' : baselineText),
    ]);
  }
}
