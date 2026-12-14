import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/providers/app_state.dart';
import '../home/home_screen.dart';

const Color _kBg = Color(0xFF0B0B0F);
const Color _kCard = Color(0xFF14141B);
const Color _kText = Color(0xFFF8FAFC);
const Color _kSub = Color(0xFF94A3B8);
const Color _kAccent = Color(0xFF5B5CFF);

class _Slide {
  final String title;
  final String line;
  const _Slide(this.title, this.line);
}

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  static const List<_Slide> _slides = [
    _Slide('Your day, prioritized', 'Quests, XP and streaks for today.'),
    _Slide('One path', 'Programs break goals into daily missions.'),
    _Slide('Coached by your data', 'Ask Coach anything. Analysis, not pep talk.'),
    _Slide('Progress you can see', 'Levels, ranks and attributes track growth.'),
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
        curve: Curves.easeInOut,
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
            ClipRect(
              child: SizedBox(
                height: 3,
                width: double.infinity,
                child: LinearProgressIndicator(
                  value: (_currentPage + 1) / _slides.length,
                  backgroundColor: _kCard,
                  valueColor: const AlwaysStoppedAnimation<Color>(_kAccent),
                  minHeight: 3,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 4, 0),
              child: Row(
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: _kSub,
                    ),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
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
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _pad(index + 1),
                          softWrap: false,
                          style: GoogleFonts.poppins(
                            fontSize: 52,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -2,
                            color: _kAccent,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          s.title,
                          maxLines: 2,
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            color: _kText,
                          ),
                        ),
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 40),
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: _kAccent,
                      foregroundColor: _kBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      _currentPage == _slides.length - 1
                          ? 'Get Started'
                          : 'Continue',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _kBg,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
