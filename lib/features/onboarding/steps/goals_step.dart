import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';

import '../../../core/data/strive_rpg.dart';
import '../onboarding_widgets.dart';
import 'package:strive/core/theme/app_layout.dart';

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
      const OnboardingEyebrow('Step 02 · Your focus'),
      const SizedBox(height: 14),
      const OnboardingHeadline('What do you want\nto improve?'),
      const SizedBox(height: 12),
      const OnboardingHelper(
          'Pick the areas that matter most. Coach tunes your path around them.'),
      const SizedBox(height: 24),
      OnboardingTileGrid(
        children: kFocusAreas.map((area) {
          return OnboardingChoiceTile(
            label: area,
            icon: focusAreaIcon(area),
            selected: selectedFocusAreas.contains(area),
            onTap: () => onToggleFocus(area),
          );
        }).toList(),
      ).animate().fadeIn(delay: 150.ms),
      for (final area in selected) ...[
        const SizedBox(height: 14),
        OnboardingPanel(
          children: [
            OnboardingSectionTitle(
              label: area,
              icon: focusAreaIcon(area),
            ),
            const SizedBox(height: 4),
            Text(
              'What feels hardest right now?',
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 14),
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
        ),
      ],
      const SizedBox(height: 34),
      const OnboardingHeadline('Anything specific?', size: 26),
      const SizedBox(height: 10),
      const OnboardingHelper(
          'Pick up to 8. Coach builds programs around them.'),
      const SizedBox(height: 20),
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
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: TextField(
                controller: customController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onAddCustom(),
                cursorColor: AppColors.primary,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.text(context),
                ),
                decoration: InputDecoration(
                  hintText: 'Add your own',
                  hintStyle: GoogleFonts.manrope(
                      fontSize: 14,
                      color: AppThemeColors.textSecondary(context)),
                  filled: true,
                  fillColor: AppThemeColors.card(context),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide:
                        BorderSide(color: AppThemeColors.border(context)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide:
                        BorderSide(color: AppThemeColors.border(context)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onAddCustom,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child:
                  const Icon(Icons.add_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 220.ms),
      const SizedBox(height: 8),
    ]);
  }
}
