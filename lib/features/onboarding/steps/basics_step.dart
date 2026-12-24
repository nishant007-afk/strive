import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme_colors.dart';

import '../../../widgets/strive_logo.dart';
import '../onboarding_widgets.dart';

const List<String> kStudentOptions = [
  'School',
  'College',
  'University',
  'Not a student',
];

/// Step 1: welcome + identity basics (name required; age/status feed
/// Coach validation in the parent screen).
class BasicsStep extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController ageController;
  final TextEditingController occupationController;
  final String? studentStatus;
  final ValueChanged<String> onStatusChanged;

  const BasicsStep({
    super.key,
    required this.nameController,
    required this.ageController,
    required this.occupationController,
    required this.studentStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingScrollable([
      Row(
        children: [
          const StriveLogo(size: 30, borderRadius: 9, showGlow: false),
          const SizedBox(width: 10),
          Text(
            'STRIVE',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 3.2,
              color: AppThemeColors.textSecondary(context),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
      const SizedBox(height: 28),
      const OnboardingEyebrow('Step 01 · About you')
          .animate()
          .fadeIn(delay: 80.ms),
      const SizedBox(height: 14),
      const OnboardingHeadline("Let's start\nwith you.")
          .animate()
          .fadeIn(delay: 140.ms)
          .slideY(begin: 0.08, curve: Curves.easeOut),
      const SizedBox(height: 12),
      const OnboardingHelper('A few basics so Coach can shape your path.')
          .animate()
          .fadeIn(delay: 200.ms),
      const SizedBox(height: 28),
      OnboardingField(
        controller: nameController,
        hint: 'Your name',
        icon: Icons.person_outline_rounded,
      ),
      const SizedBox(height: 12),
      OnboardingField(
        controller: ageController,
        hint: 'Age',
        icon: Icons.cake_outlined,
        keyboardType: TextInputType.number,
      ),
      const SizedBox(height: 12),
      OnboardingField(
        controller: occupationController,
        hint: 'What you do',
        icon: Icons.work_outline_rounded,
        action: TextInputAction.done,
      ),
      const SizedBox(height: 30),
      const OnboardingLabel("I'm currently"),
      const SizedBox(height: 12),
      OnboardingTileGrid(
        children: kStudentOptions.map((option) {
          return OnboardingChoiceTile(
            label: option,
            icon: studentStatusIcon(option),
            selected: studentStatus == option,
            onTap: () => onStatusChanged(option),
          );
        }).toList(),
      ).animate().fadeIn(delay: 260.ms),
    ]);
  }
}
