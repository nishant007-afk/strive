import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared building blocks for the onboarding step widgets.
/// Flat Obsidian styling: ink surfaces, hairline borders, single accent.
const Color kOnboardingBg = Color(0xFF141210);
const Color kOnboardingCard = Color(0xFF211E1A);
const Color kOnboardingBorder = Color(0xFF38332B);
const Color kOnboardingBorderBright = Color(0xFF4A4438);
const Color kOnboardingText = Color(0xFFF5F0E6);
const Color kOnboardingSub = Color(0xFFB9B0A0);
const Color kOnboardingAccent = Color(0xFF145C8A);

final List<Map<String, String>> kSuggestedInterests = [
  {'title': 'Poetry', 'area': 'Personal Growth'},
  {'title': 'Guitar', 'area': 'Personal Growth'},
  {'title': 'Public Speaking', 'area': 'Confidence'},
  {'title': 'Coding', 'area': 'Academics'},
  {'title': 'Graphic Design', 'area': 'Knowledge'},
  {'title': 'Cooking', 'area': 'Personal Growth'},
  {'title': 'Photography', 'area': 'Knowledge'},
  {'title': 'Journaling', 'area': 'Personal Growth'},
  {'title': 'Meditation', 'area': 'Sleep'},
  {'title': 'Running', 'area': 'Fitness'},
  {'title': 'Calisthenics', 'area': 'Fitness'},
  {'title': 'Chess', 'area': 'Knowledge'},
  {'title': 'Debate', 'area': 'Social Skills'},
  {'title': 'Video Editing', 'area': 'Knowledge'},
  {'title': 'Music Production', 'area': 'Personal Growth'},
  {'title': 'Drawing', 'area': 'Personal Growth'},
  {'title': 'Spanish', 'area': 'Knowledge'},
  {'title': 'Japanese', 'area': 'Knowledge'},
  {'title': 'Startup Ideas', 'area': 'Money'},
  {'title': 'Budgeting', 'area': 'Money'},
  {'title': 'Skincare routine', 'area': 'Skincare'},
  {'title': 'Style basics', 'area': 'Style'},
  {'title': 'Cricket', 'area': 'Fitness'},
  {'title': 'Football', 'area': 'Fitness'},
  {'title': 'Swimming', 'area': 'Fitness'},
  {'title': 'Yoga', 'area': 'Fitness'},
  {'title': 'Discipline streaks', 'area': 'Discipline'},
  {'title': 'Deep work', 'area': 'Productivity'},
];

class OnboardingHeadline extends StatelessWidget {
  final String text;
  final double size;

  const OnboardingHeadline(this.text, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        color: kOnboardingText,
      ),
    );
  }
}

class OnboardingLabel extends StatelessWidget {
  final String text;

  const OnboardingLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: kOnboardingSub,
      ),
    );
  }
}

class OnboardingHelper extends StatelessWidget {
  final String text;

  const OnboardingHelper(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: 14,
        height: 1.45,
        color: kOnboardingSub,
      ),
    );
  }
}

class OnboardingScrollable extends StatelessWidget {
  final List<Widget> children;

  const OnboardingScrollable(this.children, {super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class OnboardingField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final TextInputAction action;

  const OnboardingField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.action = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textAlign: TextAlign.center,
        textInputAction: action,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: kOnboardingText,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(fontSize: 15, color: kOnboardingSub),
          filled: true,
          fillColor: kOnboardingCard,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kOnboardingBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kOnboardingBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kOnboardingAccent, width: 1.4),
          ),
        ),
      ),
    );
  }
}

class OnboardingChipGrid extends StatelessWidget {
  final List<Widget> children;

  const OnboardingChipGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 10, children: children);
  }
}

/// Chip matching the single-accent system: solid steel-blue fill with dark
/// text when selected, flat card surface otherwise, >=48dp touch target.
class FlowChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FlowChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<FlowChip> createState() => _FlowChipState();
}

class _FlowChipState extends State<FlowChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.0, end: 1.06)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: ConstantTween<double>(1.06),
      weight: 15,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.06, end: 1.0)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 45,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(covariant FlowChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selected && widget.selected) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? kOnboardingAccent : kOnboardingCard,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              height: 1,
              color: selected ? kOnboardingBg : kOnboardingText,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
