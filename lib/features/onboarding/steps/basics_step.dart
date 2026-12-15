import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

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
      const StriveLogo(size: 64, borderRadius: 16, showGlow: false)
          .animate()
          .fadeIn(duration: 400.ms),
      const SizedBox(height: 24),
      Text(
        'STRIVE',
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 4,
          color: kOnboardingSub,
        ),
      ).animate().fadeIn(delay: 120.ms),
      const SizedBox(height: 16),
      const OnboardingHeadline('Level up\nwho you are.', size: 36)
          .animate()
          .fadeIn(delay: 220.ms)
          .slideY(begin: 0.12),
      const SizedBox(height: 40),
      OnboardingField(controller: nameController, hint: 'Your name'),
      const SizedBox(height: 16),
      OnboardingField(
        controller: ageController,
        hint: 'Age',
        keyboardType: TextInputType.number,
      ),
      const SizedBox(height: 16),
      OnboardingField(
        controller: occupationController,
        hint: 'What you do',
        action: TextInputAction.done,
      ),
      const SizedBox(height: 24),
      const OnboardingLabel('Status'),
      const SizedBox(height: 16),
      OnboardingChipGrid(
        children: kStudentOptions.map((option) {
          return FlowChip(
            label: option,
            selected: studentStatus == option,
            onTap: () => onStatusChanged(option),
          );
        }).toList(),
      ),
    ]);
  }
}
