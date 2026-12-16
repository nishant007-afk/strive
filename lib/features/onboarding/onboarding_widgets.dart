import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared building blocks for the onboarding step widgets.
/// Warm-ink styling: charcoal surfaces, hairline borders, one steel accent.
const Color kOnboardingBg = Color(0xFF141210);
const Color kOnboardingCard = Color(0xFF211E1A);
const Color kOnboardingBorder = Color(0xFF38332B);
const Color kOnboardingBorderBright = Color(0xFF4A4438);
const Color kOnboardingText = Color(0xFFF5F0E6);
const Color kOnboardingSub = Color(0xFFB9B0A0);
const Color kOnboardingAccent = Color(0xFF145C8A);
const Color kOnboardingAccentBright = Color(0xFF4A90C2);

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

IconData focusAreaIcon(String area) {
  switch (area) {
    case 'Academics':
      return Icons.menu_book_rounded;
    case 'Confidence':
      return Icons.record_voice_over_rounded;
    case 'Fitness':
      return Icons.fitness_center_rounded;
    case 'Style':
      return Icons.checkroom_rounded;
    case 'Discipline':
      return Icons.shield_outlined;
    case 'Digital Control':
      return Icons.smartphone_rounded;
    case 'Sleep':
      return Icons.nightlight_round;
    case 'Social Skills':
      return Icons.groups_rounded;
    case 'Grooming':
      return Icons.content_cut_rounded;
    case 'Skincare':
      return Icons.spa_rounded;
    case 'Money':
      return Icons.savings_rounded;
    case 'Knowledge':
      return Icons.lightbulb_outline_rounded;
    case 'Productivity':
      return Icons.rocket_launch_rounded;
    case 'Personal Growth':
      return Icons.trending_up_rounded;
    default:
      return Icons.auto_awesome_rounded;
  }
}

IconData studentStatusIcon(String option) {
  switch (option) {
    case 'School':
      return Icons.school_outlined;
    case 'College':
      return Icons.apartment_rounded;
    case 'University':
      return Icons.account_balance_rounded;
    default:
      return Icons.work_outline_rounded;
  }
}

/// Small uppercase kicker with a short accent rule.
class OnboardingEyebrow extends StatelessWidget {
  final String text;

  const OnboardingEyebrow(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 2,
          decoration: BoxDecoration(
            color: kOnboardingAccentBright,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: kOnboardingSub,
          ),
        ),
      ],
    );
  }
}

class OnboardingHeadline extends StatelessWidget {
  final String text;
  final double size;

  const OnboardingHeadline(this.text, {super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 3,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: size,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.1,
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
      maxLines: 3,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: 14,
        height: 1.5,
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
  final IconData? icon;
  final TextInputType? keyboardType;
  final TextInputAction action;

  const OnboardingField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.keyboardType,
    this.action = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textAlign: TextAlign.left,
        textInputAction: action,
        cursorColor: kOnboardingAccentBright,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: kOnboardingText,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.w400,
            color: kOnboardingSub.withValues(alpha: 0.8),
          ),
          filled: true,
          fillColor: kOnboardingCard,
          prefixIcon: icon == null
              ? null
              : Align(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(icon, size: 20, color: kOnboardingSub),
                  ),
                ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 48, minHeight: 24),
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
            borderSide:
                const BorderSide(color: kOnboardingAccentBright, width: 1.4),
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

/// Two-column tile grid used for focus areas and student status.
class OnboardingTileGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const OnboardingTileGrid({
    super.key,
    required this.children,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Flat panel used to group a section of the form.
class OnboardingPanel extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const OnboardingPanel({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: kOnboardingCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kOnboardingBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class OnboardingSectionTitle extends StatelessWidget {
  final String label;
  final IconData icon;

  const OnboardingSectionTitle({
    super.key,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: kOnboardingAccent.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: kOnboardingAccentBright),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: kOnboardingText,
            ),
          ),
        ),
      ],
    );
  }
}

/// Chip matching the single-accent system: solid steel fill with white text
/// when selected, flat card surface otherwise, >=44dp touch target.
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
      tween: Tween<double>(begin: 1.0, end: 1.05)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: ConstantTween<double>(1.05),
      weight: 15,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.05, end: 1.0)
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
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? kOnboardingAccent : kOnboardingCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? kOnboardingAccentBright : kOnboardingBorder,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded,
                    size: 13, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.1,
                    color: selected ? Colors.white : kOnboardingText,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tall selectable tile with an icon, a label and optional caption.
class OnboardingChoiceTile extends StatelessWidget {
  final String label;
  final String? caption;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const OnboardingChoiceTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? kOnboardingAccent : kOnboardingCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? kOnboardingAccentBright : kOnboardingBorder,
            width: selected ? 1.2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: kOnboardingAccent.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.16)
                        : kOnboardingBorder.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? Colors.white : kOnboardingSub,
                  ),
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.add_rounded,
                  size: 16,
                  color: selected
                      ? Colors.white
                      : kOnboardingSub.withValues(alpha: 0.7),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              maxLines: 2,
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : kOnboardingText,
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 3),
              Text(
                caption!,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.75)
                      : kOnboardingSub,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Soft square icon badge used in summary rows.
class OnboardingIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool filled;

  const OnboardingIconBadge({
    super.key,
    required this.icon,
    this.size = 36,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled
            ? kOnboardingAccent
            : kOnboardingAccent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        icon,
        size: size * 0.5,
        color: filled ? Colors.white : kOnboardingAccentBright,
      ),
    );
  }
}
