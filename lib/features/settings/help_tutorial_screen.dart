import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../onboarding/walkthrough_screen.dart';

const Color _accent = Color(0xFF5B5CFF);
const Color _hairline = Color(0x14FFFFFF);

class HelpTutorialScreen extends StatefulWidget {
  const HelpTutorialScreen({super.key});

  @override
  State<HelpTutorialScreen> createState() => _HelpTutorialScreenState();
}

class _HelpTutorialScreenState extends State<HelpTutorialScreen> {
  static const _getStarted = [
    ('Home Tutorial', 'Your dashboard, Life Score and One Thing, in that order. Start here on day one.'),
    ('One Thing', 'Focus on the single most important action. Everything else is noise until it is done.'),
    ('Daily Challenges', 'Personalized daily tasks picked from your own data. Clear them before the day ends.'),
  ];

  static const _tutorials = [
    ('Task Tutorial', 'Create quests, organize them, close them. Proof beats intention.'),
    ('Habit Tutorial', 'Build routines and keep streaks alive. Consistency is the whole game.'),
    ('Coach Tutorial', 'Get personalized insights and advice tuned to your goals.'),
    ('Analytics Tutorial', 'Understand your patterns. The data does not flatter you.'),
    ('Rewards Tutorial', 'XP, coins, achievements and leveling up as proof of work.'),
  ];

  static const _features = [
    ('Reality Check', 'An honest analysis of your behavior. No cushioning.'),
    ('Life Autopsy', 'A weekly review of your progress. What worked, what did not.'),
    ('Future Me', 'See where your current habits could lead you in 30, 90 or 365 days.'),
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
    Widget section(String index, String label, List<(String, String)> rows,
            {int offset = 0}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NumberedHead(index, label),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(height: 1, thickness: 1, color: _hairline),
              _FaqRow(
                number: offset + i + 1,
                title: rows[i].$1,
                description: rows[i].$2,
                expanded: _expanded.contains('$index-$i'),
                onTap: () => _toggle('$index-$i'),
              ),
            ],
          ],
        );

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppThemeColors.text(context)),
        ),
        title: Text('Help & Tutorials',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          section('01', 'Get Started', _getStarted)
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),
          section('02', 'Tutorials', _tutorials, offset: _getStarted.length)
              .animate()
              .fadeIn(duration: 450.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),
          section('03', 'Features & Support', _features,
                  offset: _getStarted.length + _tutorials.length)
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppLayout.xxl),

          // Walkthrough replay: ghost button.
          SizedBox(
            height: 52,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WalkthroughScreen())),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white24, width: 1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.replay_rounded,
                      size: 18, color: AppThemeColors.text(context)),
                  const SizedBox(width: 10),
                  Text('Replay the walkthrough',
                      style: GoogleFonts.poppins(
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
                style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: AppThemeColors.textTertiary(context))),
          ),
        ],
      ),
    );
  }
}

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;

  const _NumberedHead(this.index, this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Row(
        children: [
          Text(
            index,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: _accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: AppThemeColors.textTertiary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqRow extends StatelessWidget {
  final int number;
  final String title;
  final String description;
  final bool expanded;
  final VoidCallback onTap;

  const _FaqRow({
    required this.number,
    required this.title,
    required this.description,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(number.toString().padLeft(2, '0'),
                        style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: expanded ? _accent : AppThemeColors.textTertiary(context))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title,
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: AppThemeColors.text(context))),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.expand_more_rounded,
                        size: 20,
                        color: AppThemeColors.textTertiary(context)),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: Alignment.topLeft,
                child: expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8, left: 40),
                        child: Text(description,
                            softWrap: true,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.5,
                                color:
                                    AppThemeColors.textSecondary(context))),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
