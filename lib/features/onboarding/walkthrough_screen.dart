import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/strive_logo.dart';
import '../home/home_screen.dart';

const Color _kBg = Color(0xFF141210);
const Color _kCard = Color(0xFF211E1A);
const Color _kBorder = Color(0xFF38332B);
const Color _kText = Color(0xFFF5F0E6);
const Color _kSub = Color(0xFFB9B0A0);
const Color _kAccent = Color(0xFF145C8A);
const Color _kAccentBright = Color(0xFF4A90C2);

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
    _Slide('Coached by your data', 'Ask Coach anything. Analysis, not pep talk.',
        'COACH', 'AI coach', Icons.insights_rounded, Icons.auto_awesome_rounded),
    _Slide('Progress you can see', 'Levels, ranks and attributes track growth.',
        'PROGRESS', 'Level 7', Icons.trending_up_rounded, Icons.military_tech_rounded),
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
        duration: const Duration(milliseconds: 400),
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

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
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
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: _kSub,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      foregroundColor: _kSub,
                    ),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _kSub,
                      ),
                    ),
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
                        Text(
                          '${_pad(index + 1)} / ${_pad(_slides.length)}  ·  ${s.eyebrow}',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: _kSub,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.title,
                          maxLines: 2,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            color: _kText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.line,
                          maxLines: 2,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            height: 1.45,
                            color: _kSub,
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
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOut,
                            width: i == _currentPage ? 22 : 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? _kAccentBright
                                  : _kBorder,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: _kAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _slides.length - 1
                                  ? 'Get Started'
                                  : 'Continue',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              _currentPage == _slides.length - 1
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                              color: Colors.white,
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

/// Composed hero visual for a walkthrough slide: layered shapes, a central
/// icon tile and two floating pills. Built from primitives so it needs no
/// image assets.
class _SlideVisual extends StatelessWidget {
  final _Slide slide;

  const _SlideVisual({required this.slide});

  Widget _pill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _kBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _kAccentBright),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: _kText,
            ),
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
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [_kCard, _kBg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kAccent.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kAccent.withValues(alpha: 0.08),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: _kAccent,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: _kAccent.withValues(alpha: 0.45),
                        blurRadius: 34,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Icon(slide.icon, size: 42, color: Colors.white),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 150,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _kText.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 104,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _kSub.withValues(alpha: 0.35),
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
                          color: i == 0 ? _kAccentBright : _kBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(top: 18, left: 18, child: _pill('STRIVE', Icons.bolt_rounded)),
          Positioned(
              bottom: 18, right: 18, child: _pill(slide.badge, slide.badgeIcon)),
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
                      color: _kBorder.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      [Icons.local_fire_department_rounded, Icons.workspace_premium_rounded, Icons.bolt_rounded][i],
                      size: 12,
                      color: _kSub,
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
