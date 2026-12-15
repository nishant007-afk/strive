import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../onboarding_widgets.dart';

const List<String> kScreenTimeOptions = ['<1h', '1-2h', '2-4h', '4-6h', '6h+'];
const List<String> kSleepOptions = ['Under 5h', '5-6h', '6-7h', '7-8h', '8h+'];

const Map<String, String> kSliderLabels = {
  'Academics': 'Academic performance',
  'Confidence': 'Confidence',
  'Fitness': 'Fitness',
  'Style': 'Style satisfaction',
  'Discipline': 'Discipline',
  'Digital Control': 'Control over phone usage',
  'Sleep': 'Sleep quality',
  'Social Skills': 'Social life',
  'Grooming': 'Grooming',
  'Skincare': 'Skin',
  'Money': 'Money habits',
  'Knowledge': 'Learning',
  'Productivity': 'Productivity',
  'Personal Growth': 'Overall growth',
};

/// Step 3: honest baselines (sliders + screen-time/sleep context) and
/// the goals the user wants to accomplish (at least one required,
/// enforced by the parent).
class BaselinesStep extends StatelessWidget {
  final List<String> selectedAreas;
  final Map<String, double> baselineDraft;
  final String? screenTime;
  final String? sleepHours;
  final List<String> goals;
  final List<String> selectedGoals;
  final void Function(String area, double value) onBaselineChanged;
  final ValueChanged<String> onScreenTimeChanged;
  final ValueChanged<String> onSleepChanged;
  final ValueChanged<String> onToggleGoal;

  const BaselinesStep({
    super.key,
    required this.selectedAreas,
    required this.baselineDraft,
    required this.screenTime,
    required this.sleepHours,
    required this.goals,
    required this.selectedGoals,
    required this.onBaselineChanged,
    required this.onScreenTimeChanged,
    required this.onSleepChanged,
    required this.onToggleGoal,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingScrollable([
      const OnboardingHeadline('Your starting point'),
      const SizedBox(height: 40),
      for (final area in selectedAreas) ...[
        _BaselineRow(
          label: kSliderLabels[area] ?? area,
          value: baselineDraft[area] ?? 5,
          onChanged: (v) => onBaselineChanged(area, v),
        ),
        if (area == 'Digital Control') ...[
          const SizedBox(height: 16),
          const OnboardingLabel('Daily screen time'),
          const SizedBox(height: 16),
          OnboardingChipGrid(
            children: kScreenTimeOptions.map((option) {
              return FlowChip(
                label: option,
                selected: screenTime == option,
                onTap: () => onScreenTimeChanged(option),
              );
            }).toList(),
          ),
        ],
        if (area == 'Sleep') ...[
          const SizedBox(height: 16),
          const OnboardingLabel('Sleep duration'),
          const SizedBox(height: 16),
          OnboardingChipGrid(
            children: kSleepOptions.map((option) {
              return FlowChip(
                label: option,
                selected: sleepHours == option,
                onTap: () => onSleepChanged(option),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
      ],
      const SizedBox(height: 24),
      const OnboardingHeadline('What do you want to accomplish?'),
      const SizedBox(height: 40),
      OnboardingChipGrid(
        children: [
          for (final goal in goals)
            FlowChip(
              label: goal,
              selected: selectedGoals.contains(goal),
              onTap: () => onToggleGoal(goal),
            ),
        ],
      ).animate().fadeIn(delay: 150.ms),
    ]);
  }
}

class _BaselineRow extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _BaselineRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: kOnboardingSub,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                activeTrackColor: kOnboardingAccent,
                inactiveTrackColor: kOnboardingBorder,
                thumbColor: kOnboardingAccent,
                overlayColor: kOnboardingAccent.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: value,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${value.round()}',
              textAlign: TextAlign.right,
              softWrap: false,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kOnboardingText,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }
}
