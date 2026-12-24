import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/strive_logo.dart';
import '../home/home_screen.dart';

class _Slide {
  final String title;
  final String line;
  final String eyebrow;
  final String badge;
  final IconData icon;
  final IconData badgeIcon;

  const _Slide(this.title, this.line, this.eyebrow, this.badge, this.icon,
      this.badgeIcon);
}

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  static const List<_Slide> _slides = [
    _Slide('Your day, prioritized', 'Quests, XP and streaks for today.',
        'TODAY', '+20 XP', Icons.today_rounded, Icons.bolt_rounded),
    _Slide('One path', 'Programs break goals into daily missions.', 'JOURNEY',
        '3 programs', Icons.route_rounded, Icons.flag_rounded),
    _Slide(
        'Coached by your data',
        'Ask Coach anything. Analysis, not pep talk.',
        'COACH',
        'AI coach',
        Icons.insights_rounded,
        Icons.auto_awesome_rounded),
    _Slide(
        'Progress you can see',
        'Levels, ranks and attributes track growth.',
        'PROGRESS',
        'Level 7',
        Icons.trending_up_rounded,
        Icons.military_tech_rounded),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    context.read<AppState>().completeFirstLaunch();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 14, 0),
              child: Row(
                children: [
                  const StriveLogo(size: 26, borderRadius: 8, showGlow: false),
                  const SizedBox(width: 9),
                  Text(
                    'STRIVE',
                    style: AppType.micro(context).copyWith(letterSpacing: 2.4),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      foregroundColor: AppThemeColors.textSecondary(context),
                    ),
                    child: Text('Skip', style: AppType.bodySmall(context)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final s = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _SlideVisual(slide: s)),
                        const SizedBox(height: 28),
                        Text(s.eyebrow, style: AppType.micro(context)),
                        const SizedBox(height: 10),
                        Text(
                          s.title,
                          maxLines: 2,
                          softWrap: true,
                          style: AppType.display(context),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.line,
                          maxLines: 2,
                          softWrap: true,
                          style: AppType.body(context).copyWith(
                            color: AppThemeColors.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: i == _currentPage ? 22 : 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? AppColors.primary
                                  : AppThemeColors.border(context),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _slides.length - 1
                                  ? 'Get started'
                                  : 'Continue',
                              style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _currentPage == _slides.length - 1
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Composed hero visual for a walkthrough slide: a flat card, a central icon
/// tile and two floating pills. Built from primitives, no image assets.
class _SlideVisual extends StatelessWidget {
  final _Slide slide;

  const _SlideVisual({required this.slide});

  Widget _pill(BuildContext context, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppType.label(context).copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Icon(slide.icon, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 150,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppThemeColors.text(context).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 104,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppThemeColors.textTertiary(context)
                        .withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: i == 0 ? 20 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == 0
                              ? AppColors.primary
                              : AppThemeColors.border(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
              top: 18,
              left: 18,
              child: _pill(context, 'STRIVE', Icons.bolt_rounded)),
          Positioned(
              bottom: 18,
              right: 18,
              child: _pill(context, slide.badge, slide.badgeIcon)),
          Positioned(
            bottom: 20,
            left: 18,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color:
                          AppThemeColors.border(context).withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      [
                        Icons.local_fire_department_rounded,
                        Icons.workspace_premium_rounded,
                        Icons.bolt_rounded
                      ][i],
                      size: 12,
                      color: AppThemeColors.textTertiary(context),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
