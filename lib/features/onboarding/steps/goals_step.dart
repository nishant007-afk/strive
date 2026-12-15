import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/strive_rpg.dart';
import '../onboarding_widgets.dart';

/// Step 2: focus areas, per-area struggles, and specific interests
/// (all optional except at least one focus area, enforced by the parent).
class GoalsStep extends StatelessWidget {
  final List<String> selectedFocusAreas;
  final Map<String, Set<String>> struggles;
  final List<Map<String, String>> interests;
  final List<Map<String, String>> customInterests;
  final TextEditingController customController;
  final bool Function(String title) hasInterest;
  final ValueChanged<String> onToggleFocus;
  final void Function(String area, String option) onToggleStruggle;
  final ValueChanged<Map<String, String>> onToggleInterest;
  final VoidCallback onAddCustom;

  const GoalsStep({
    super.key,
    required this.selectedFocusAreas,
    required this.struggles,
    required this.interests,
    required this.customInterests,
    required this.customController,
    required this.hasInterest,
    required this.onToggleFocus,
    required this.onToggleStruggle,
    required this.onToggleInterest,
    required this.onAddCustom,
  });

  @override
  Widget build(BuildContext context) {
    final selected = kFocusAreas.where(selectedFocusAreas.contains).toList();
    return OnboardingScrollable([
      const OnboardingHeadline('What do you want to improve?'),
      const SizedBox(height: 40),
      OnboardingChipGrid(
        children: kFocusAreas.map((area) {
          return FlowChip(
            label: area,
            selected: selectedFocusAreas.contains(area),
            onTap: () => onToggleFocus(area),
          );
        }).toList(),
      ).animate().fadeIn(delay: 150.ms),
      for (final area in selected) ...[
        const SizedBox(height: 32),
        OnboardingLabel(area),
        const SizedBox(height: 16),
        OnboardingChipGrid(
          children: [
            for (final option in kStrugglesByArea[area] ?? const <String>[])
              FlowChip(
                label: option,
                selected: struggles[area]?.contains(option) ?? false,
                onTap: () => onToggleStruggle(area, option),
              ),
          ],
        ),
      ],
      const SizedBox(height: 40),
      const OnboardingHeadline('Anything specific?'),
      const SizedBox(height: 16),
      const OnboardingHelper('Pick up to 8. Coach builds programs around them.'),
      const SizedBox(height: 24),
      OnboardingChipGrid(
        children: [
          for (final item in [...kSuggestedInterests, ...customInterests])
            FlowChip(
              label: item['title'] ?? '',
              selected: hasInterest(item['title'] ?? ''),
              onTap: () => onToggleInterest(item),
            ),
        ],
      ).animate().fadeIn(delay: 150.ms),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: customController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onAddCustom(),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: kOnboardingText,
                ),
                decoration: InputDecoration(
                  hintText: 'Add your own',
                  hintStyle: GoogleFonts.poppins(
                      fontSize: 14, color: kOnboardingSub),
                  filled: true,
                  fillColor: kOnboardingCard,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: kOnboardingBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: kOnboardingBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: kOnboardingAccent, width: 1.4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onAddCustom,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kOnboardingAccent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Add',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kOnboardingBg,
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 220.ms),
      const SizedBox(height: 8),
    ]);
  }
}
