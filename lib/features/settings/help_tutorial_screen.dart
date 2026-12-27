import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../onboarding/walkthrough_screen.dart';

class HelpTutorialScreen extends StatefulWidget {
  const HelpTutorialScreen({super.key});

  @override
  State<HelpTutorialScreen> createState() => _HelpTutorialScreenState();
}

class _HelpTutorialScreenState extends State<HelpTutorialScreen> {
  static const _getStarted = [
    (
      'Home Tutorial',
      'Your dashboard, Life Score and One Thing, in that order.'
    ),
    (
      'One Thing',
      'Focus on the single most important action for the day.'
    ),
    (
      'Daily Challenges',
      'Personalized daily tasks picked from your own data. Clear them before the day ends.'
    ),
  ];

  static const _tutorials = [
    (
      'Task Tutorial',
      'Create quests, organize them, close them.'
    ),
    (
      'Habit Tutorial',
      'Build routines and keep streaks alive.'
    ),
    (
      'Coach Tutorial',
      'Get personalized insights and advice tuned to your goals.'
    ),
    (
      'Analytics Tutorial',
      'See your patterns across tasks, habits and streaks.'
    ),
    (
      'XP & Achievements',
      'XP, coins, achievements and levels track what you have finished.'
    ),
  ];

  static const _features = [
    ('Reality Check', 'An honest analysis of your behavior.'),
    (
      'Life Autopsy',
      'A weekly review of your progress. What worked, what did not.'
    ),
    (
      'Future Me',
      'See where your current habits could lead you in 30, 90 or 365 days.'
    ),
  ];

  final Set<String> _expanded = {};

  void _toggle(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      if (!_expanded.add(key)) _expanded.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget section(String label, List<(String, String)> rows) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHead(label),
            for (var i = 0; i < rows.length; i++) ...[
              _FaqRow(
                title: rows[i].$1,
                description: rows[i].$2,
                expanded: _expanded.contains('$label-$i'),
                onTap: () => _toggle('$label-$i'),
              ),
            ],
          ],
        );

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text('Help & Tutorials', style: AppType.h1(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          section('Get Started', _getStarted)
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),
          section('Tutorials', _tutorials)
              .animate()
              .fadeIn(duration: 450.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),
          section('Features & Support', _features)
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),

          // Walkthrough replay: ghost button.
          SizedBox(
            height: 52,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const WalkthroughScreen())),
              style: OutlinedButton.styleFrom(
                side:
                    BorderSide(color: AppThemeColors.border(context), width: 1),
                backgroundColor: AppThemeColors.card(context),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.replay_rounded,
                      size: 18, color: AppThemeColors.text(context)),
                  const SizedBox(width: 10),
                  Text('Replay the walkthrough',
                      style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.text(context))),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 550.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.lg),
          Center(
            child: Text('Stuck? Your Coach has seen this before.',
                softWrap: true,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    color: AppThemeColors.textTertiary(context))),
          ),
        ],
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  final String title;

  const _SectionHead(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Text(title, style: AppType.title(context)),
    );
  }
}

class _FaqRow extends StatelessWidget {
  final String title;
  final String description;
  final bool expanded;
  final VoidCallback onTap;

  const _FaqRow({
    required this.title,
    required this.description,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(title,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        height: 1.3,
                        color: AppThemeColors.text(context))),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.expand_more_rounded,
                    size: 20, color: AppThemeColors.textTertiary(context)),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topLeft,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(description,
                        softWrap: true,
                        style: GoogleFonts.manrope(
                            fontSize: 13,
                            height: 1.5,
                            color: AppThemeColors.textSecondary(context))),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
