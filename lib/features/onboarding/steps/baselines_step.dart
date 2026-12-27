import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

import '../onboarding_widgets.dart';
import 'package:strive/core/theme/app_layout.dart';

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
      const OnboardingEyebrow('Step 03 · Starting point'),
      const SizedBox(height: 14),
      const OnboardingHeadline('Be honest about\ntoday.'),
      const SizedBox(height: 12),
      const OnboardingHelper(
          'This sets your level, not your limits. Nothing here is a grade.'),
      const SizedBox(height: 24),
      for (final area in selectedAreas) ...[
        _BaselineCard(
          area: area,
          label: kSliderLabels[area] ?? area,
          value: baselineDraft[area] ?? 5,
          onChanged: (v) => onBaselineChanged(area, v),
          screenTime: screenTime,
          sleepHours: sleepHours,
          onScreenTimeChanged: onScreenTimeChanged,
          onSleepChanged: onSleepChanged,
        ),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 22),
      const OnboardingEyebrow('Your goals'),
      const SizedBox(height: 14),
      const OnboardingHeadline('What do you want\nto accomplish?', size: 28),
      const SizedBox(height: 20),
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

class _BaselineCard extends StatelessWidget {
  final String area;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final String? screenTime;
  final String? sleepHours;
  final ValueChanged<String> onScreenTimeChanged;
  final ValueChanged<String> onSleepChanged;

  const _BaselineCard({
    required this.area,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.screenTime,
    required this.sleepHours,
    required this.onScreenTimeChanged,
    required this.onSleepChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OnboardingIconBadge(icon: focusAreaIcon(area), size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '${value.round()}',
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppThemeColors.border(context),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: value,
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: onChanged,
            ),
          ),
          if (area == 'Digital Control') ...[
            const OnboardingLabel('Daily screen time'),
            const SizedBox(height: 10),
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
            const OnboardingLabel('Sleep duration'),
            const SizedBox(height: 10),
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
          const SizedBox(height: 8),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }
}
