import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/app_secrets.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/theme/app_colors.dart';
import '../../data/providers/app_state.dart';
import 'walkthrough_screen.dart';
import '../../widgets/animated_overlay.dart';
import '../../widgets/strive_logo.dart';

const Color _kBg = Color(0xFF0B0B0F);
const Color _kCard = Color(0xFF14141B);
const Color _kBorder = Color(0xFF1E1E2E);
const Color _kBorderBright = Color(0xFF2A2A3E);
const Color _kText = Color(0xFFF8FAFC);
const Color _kSub = Color(0xFF94A3B8);
const Color _kAccent = Color(0xFF5B5CFF);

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

enum _AssessPhase { flow, analyzing, results }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalPages = 7;
  static const List<String> _studentOptions = [
    'School', 'College', 'University', 'Not a student',
  ];
  static const List<String> _screenTimeOptions = ['<1h', '1-2h', '2-4h', '4-6h', '6h+'];
  static const List<String> _sleepOptions = ['Under 5h', '5-6h', '6-7h', '7-8h', '8h+'];
  static const Map<String, String> _sliderLabels = {
    'Academics': 'Academic performance',
    'Confidence': 'Confidence',
    'Fitness': 'Fitness',
    'Style': 'Style satisfaction',
    'Discipline': 'Discipline',
    'Digital Control': 'Control over phone usage',
    'Sleep': 'Sleep quality',
    'Social Skills': 'Social life',
    'Grooming': 'Grooming',
    'Skincare': 'Skin',
    'Money': 'Money habits',
    'Knowledge': 'Learning',
    'Productivity': 'Productivity',
    'Personal Growth': 'Overall growth',
  };

  final PageController _pageController = PageController();
  int _currentPage = 0;
  _AssessPhase _phase = _AssessPhase.flow;
  OverlayEntry? _errorOverlay;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _occupationController = TextEditingController();
  final _customInterestController = TextEditingController();

  String? _studentStatus;
  List<String> _selectedFocusAreas = [];
  final Map<String, Set<String>> _struggles = {};
  final List<Map<String, String>> _interests = [];
  final List<Map<String, String>> _customInterests = [];
  Future<void>? _completionFuture;
  List<String> _skippedTitles = const [];
  bool _showAiRetry = false;
  final Map<String, double> _baselineDraft = {
    for (final a in const [
      'Academics',
      'Confidence',
      'Fitness',
      'Style',
      'Discipline',
      'Digital Control',
      'Sleep',
      'Social Skills',
      'Grooming',
      'Skincare',
      'Money',
      'Knowledge',
      'Productivity',
      'Personal Growth',
    ])
      a: 5,
  };
  String? _screenTime;
  String? _sleepHours;
  List<String> _selectedGoals = [];
  List<Map<String, dynamic>> _path = [];

  @override
  void dispose() {
    _removeErrorOverlay();
    _nameController.dispose();
    _ageController.dispose();
    _occupationController.dispose();
    _customInterestController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _removeErrorOverlay() {
    _errorOverlay?.remove();
    _errorOverlay = null;
  }

  void _showOverlayError(String message) {
    _removeErrorOverlay();
    _errorOverlay = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 20, right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(message, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500))),
                GestureDetector(
                  onTap: _removeErrorOverlay,
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_errorOverlay!);
    Future.delayed(const Duration(seconds: 3), _removeErrorOverlay);
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    _removeErrorOverlay();
    if (_currentPage == 1) {
      if (_nameController.text.trim().isEmpty) {
        _showOverlayError('Please enter your name');
        return;
      }
      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age < 10 || age > 30) {
        _showOverlayError('Enter your age');
        return;
      }
      if (_studentStatus == null) {
        _showOverlayError('Pick your student status');
        return;
      }
    }
    if (_currentPage == 2 && _selectedFocusAreas.isEmpty) {
      _showOverlayError('Please select at least one focus area');
      return;
    }
    if (_currentPage == 6 && _selectedGoals.isEmpty) {
      _showOverlayError('Pick at least one goal');
      return;
    }
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      FocusScope.of(context).unfocus();
      setState(() {
        _phase = _AssessPhase.analyzing;
        _completionFuture = _runCompletion();
      });
    }
  }

  void _goBack() {
    _removeErrorOverlay();
    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  List<String> get _flatStruggles => <String>[
        for (final area in _selectedFocusAreas) ...(_struggles[area] ?? const <String>[]),
      ];

  Map<String, dynamic> get _currentBaselines {
    final baselines = <String, dynamic>{
      for (final entry in _baselineDraft.entries)
        if (_selectedFocusAreas.contains(entry.key)) entry.key: entry.value.round(),
    };
    if (_selectedFocusAreas.contains('Digital Control') && _screenTime != null) {
      baselines['Digital Control'] = _screenTime!;
    }
    if (_selectedFocusAreas.contains('Sleep') && _sleepHours != null) {
      baselines['Sleep'] = _sleepHours!;
    }
    return baselines;
  }

  /// Runs while the analyzing screen animates: persists onboarding, then
  /// generates AI programs for picked interests and merges them into the path.
  Future<void> _runCompletion() async {
    final appState = context.read<AppState>();
    final areas = List<String>.from(_selectedFocusAreas);
    final strugglesMap = <String, List<String>>{};
    for (final area in areas) {
      final picked = _struggles[area]?.toList() ?? const <String>[];
      if (picked.isNotEmpty) strugglesMap[area] = picked;
    }

    await appState.completeOnboarding(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      occupation: _occupationController.text.trim(),
      goals: _selectedGoals,
      wakeUpTime: '07:00',
      sleepTime: '23:00',
      struggles: _flatStruggles,
      longTermGoals: _selectedGoals,
      focusAreas: areas,
    );

    await appState.rpg.completeOnboardingV2(
      areas: areas,
      struggles: strugglesMap,
      baselines: _currentBaselines,
      goals: _selectedGoals,
      studentStatus: _studentStatus ?? 'Not a student',
    );

    var showRetry = false;
    var skipped = <String>[];
    if (_interests.isNotEmpty) {
      try {
        final res = await AiProgramService.generate(
          token: appState.authToken ?? '',
          requests: List<Map<String, String>>.from(_interests),
          profile: {
            'goals': _selectedGoals,
            'struggles': _flatStruggles,
            'baselines': _currentBaselines,
          },
        );
        if (res.networkError) {
          showRetry = true;
        } else if (res.programs.isNotEmpty) {
          // Defensive re-check every AI title before it reaches the user.
          final accepted = <Map<String, dynamic>>[];
          for (final p in res.programs) {
            final title = (p['title'] ?? '').toString();
            if (_ContentGuard.check(title) != null) {
              skipped.add(title);
              continue;
            }
            accepted.add(p);
          }
          if (accepted.isNotEmpty) {
            // Catalog programs whose area is fully covered by an AI program
            // are dropped; AI instances are then appended.
            final aiAreas = <String>{for (final p in accepted) p['area'] as String};
            final merged = [
              for (final p in appState.rpg.programs)
                if (!aiAreas.contains(p['area'] as String?)) p,
              ...accepted,
            ];
            final state = appState.rpg.exportState();
            state['programs'] = merged;
            state['interests'] = [
              for (final i in _interests) Map<String, String>.from(i),
            ];
            await appState.rpg.importState(state);
            skipped = [...skipped, ...res.rejected];
          }
        }
      } catch (_) {
        showRetry = true;
      }
    }
    if (!mounted) return;
    setState(() {
      _showAiRetry = showRetry;
      _skippedTitles = skipped;
    });
  }

  Future<void> _finish() async {
    FocusScope.of(context).unfocus();
    _removeErrorOverlay();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WalkthroughScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (_phase) {
      case _AssessPhase.analyzing:
        return _AnalyzingScreen(
          includeCustomStage: _interests.isNotEmpty,
          onDone: () async {
            await _completionFuture;
            if (!mounted) return;
            setState(() {
              _path = context.read<AppState>().rpg.programs;
              _phase = _AssessPhase.results;
            });
          },
        );
      case _AssessPhase.results:
        return _ResultScreen(
          path: _path,
          onStart: _finish,
          skippedTitles: _skippedTitles,
          showAiRetry: _showAiRetry,
        );
      case _AssessPhase.flow:
        return _buildFlow(context);
    }
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  Widget _buildFlow(BuildContext context) {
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
                  value: (_currentPage + 1) / _totalPages,
                  backgroundColor: _kCard,
                  valueColor: const AlwaysStoppedAnimation<Color>(_kAccent),
                  minHeight: 3,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 20, 0),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    IconButton(
                      onPressed: _goBack,
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: _kSub, size: 20),
                    )
                  else
                    const SizedBox(width: 48, height: 48),
                  const Spacer(),
                  Text(
                    '${_pad(_currentPage + 1)} / ${_pad(_totalPages)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: _kSub,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  _removeErrorOverlay();
                  setState(() => _currentPage = index);
                },
                children: [
                  _ParallaxPage(
                    controller: _pageController,
                    index: 0,
                    currentPage: _currentPage,
                    child: _buildWelcomePage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 1,
                    currentPage: _currentPage,
                    child: _buildNamePage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 2,
                    currentPage: _currentPage,
                    child: _buildImprovePage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 3,
                    currentPage: _currentPage,
                    child: _buildStrugglesPage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 4,
                    currentPage: _currentPage,
                    child: _buildInterestsPage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 5,
                    currentPage: _currentPage,
                    child: _buildBaselinePage(),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 6,
                    currentPage: _currentPage,
                    child: _buildGoalsPage(),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: _currentPage == 0
                    ? _ghostButton('Begin', _goNext)
                    : _solidButton(
                        _currentPage == 6 ? 'Build my path' : 'Continue',
                        _goNext,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _solidButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _kAccent,
          foregroundColor: _kBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _kBg,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _ghostButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _kText,
          side: const BorderSide(color: _kBorderBright, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _kText,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _headline(String text, {double size = 32}) {
    return Text(
      text,
      maxLines: 2,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        color: _kText,
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: _kSub,
      ),
    );
  }

  Widget _helper(String text) {
    return Text(
      text,
      maxLines: 2,
      softWrap: true,
      style: GoogleFonts.poppins(
        fontSize: 14,
        height: 1.45,
        color: _kSub,
      ),
    );
  }

  Widget _scrollable(List<Widget> children) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    TextInputAction action = TextInputAction.next,
  }) {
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
          color: _kText,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(fontSize: 15, color: _kSub),
          filled: true,
          fillColor: _kCard,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: _kAccent, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _chipGrid({
    required List<Widget> children,
  }) {
    return Wrap(spacing: 10, runSpacing: 10, children: children);
  }

  // Page 1: welcome
  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              color: _kSub,
            ),
          ).animate().fadeIn(delay: 120.ms),
          const SizedBox(height: 16),
          _headline('Level up\nwho you are.', size: 36)
              .animate()
              .fadeIn(delay: 220.ms)
              .slideY(begin: 0.12),
        ],
      ),
    );
  }

  // Page 2: identity (name required; age/status feed Coach validation)
  Widget _buildNamePage() {
    return _scrollable([
      _headline('What should Coach call you?'),
      const SizedBox(height: 40),
      _field(controller: _nameController, hint: 'Your name'),
      const SizedBox(height: 16),
      _field(
        controller: _ageController,
        hint: 'Age',
        keyboardType: TextInputType.number,
      ),
      const SizedBox(height: 16),
      _field(
        controller: _occupationController,
        hint: 'What you do',
        action: TextInputAction.done,
      ),
      const SizedBox(height: 24),
      _sectionLabel('Status'),
      const SizedBox(height: 16),
      _chipGrid(
        children: _studentOptions.map((option) {
          return _FlowChip(
            label: option,
            selected: _studentStatus == option,
            onTap: () => setState(() => _studentStatus = option),
          );
        }).toList(),
      ),
    ]);
  }

  // Page 3: focus areas multi-select
  Widget _buildImprovePage() {
    return _scrollable([
      _headline('What do you want to improve?'),
      const SizedBox(height: 40),
      _chipGrid(
        children: kFocusAreas.map((area) {
          final isSelected = _selectedFocusAreas.contains(area);
          return _FlowChip(
            label: area,
            selected: isSelected,
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedFocusAreas.remove(area);
                  _struggles.remove(area);
                } else {
                  _selectedFocusAreas.add(area);
                }
              });
            },
          );
        }).toList(),
      ).animate().fadeIn(delay: 150.ms),
    ]);
  }

  // Page 4: struggles per selected area (all optional)
  Widget _buildStrugglesPage() {
    final selected = kFocusAreas.where(_selectedFocusAreas.contains).toList();
    return _scrollable([
      _headline('Any struggles?'),
      const SizedBox(height: 40),
      for (final area in selected) ...[
        _sectionLabel(area),
        const SizedBox(height: 16),
        _chipGrid(children: _struggleChips(area)),
        const SizedBox(height: 24),
      ],
    ]);
  }

  List<Widget> _struggleChips(String area) {
    final picks = _struggles.putIfAbsent(area, () => <String>{});
    final options = kStrugglesByArea[area] ?? const <String>[];
    return [
      for (final option in options)
        _FlowChip(
          label: option,
          selected: picks.contains(option),
          onTap: () {
            setState(() {
              if (picks.contains(option)) {
                picks.remove(option);
              } else {
                picks.add(option);
              }
            });
          },
        ),
    ];
  }

  // Page 5: interests (optional, max 8) -> custom AI programs later
  bool _hasInterest(String title) => _interests
      .any((e) => (e['title'] ?? '').toLowerCase() == title.toLowerCase());

  void _toggleInterest(Map<String, String> item) {
    final title = item['title'] ?? '';
    if (_hasInterest(title)) {
      setState(() {
        _interests.removeWhere(
            (e) => (e['title'] ?? '').toLowerCase() == title.toLowerCase());
      });
      return;
    }
    if (_interests.length >= 8) {
      AnimatedOverlay.showError(context, 'You can pick up to 8 interests');
      return;
    }
    setState(() {
      _interests.add({
        'title': title,
        'area': item['area'] ?? 'Personal Growth',
      });
    });
  }

  void _addCustomInterest() {
    final raw = _customInterestController.text.trim();
    if (raw.isEmpty) return;
    if (_hasInterest(raw)) {
      AnimatedOverlay.showError(context, '"$raw" is already added');
      _customInterestController.clear();
      return;
    }
    if (_interests.length >= 8) {
      AnimatedOverlay.showError(context, 'You can pick up to 8 interests');
      return;
    }
    final reason = _ContentGuard.check(raw);
    if (reason != null) {
      AnimatedOverlay.showError(context, reason);
      return;
    }
    setState(() {
      _customInterests.add({'title': raw, 'area': 'Personal Growth'});
      _interests.add({'title': raw, 'area': 'Personal Growth'});
      _customInterestController.clear();
    });
  }

  Widget _buildInterestsPage() {
    return _scrollable([
      _headline('Anything specific?'),
      const SizedBox(height: 16),
      _helper('Pick up to 8. Coach builds programs around them.'),
      const SizedBox(height: 24),
      _chipGrid(
        children: [
          for (final item in [...kSuggestedInterests, ..._customInterests])
            _FlowChip(
              label: item['title'] ?? '',
              selected: _hasInterest(item['title'] ?? ''),
              onTap: () => _toggleInterest(item),
            ),
        ],
      ).animate().fadeIn(delay: 150.ms),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: _customInterestController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCustomInterest(),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _kText,
                ),
                decoration: InputDecoration(
                  hintText: 'Add your own',
                  hintStyle: GoogleFonts.poppins(fontSize: 14, color: _kSub),
                  filled: true,
                  fillColor: _kCard,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _kBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _kBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _kAccent, width: 1.4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _addCustomInterest,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _kAccent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Add',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _kBg,
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 220.ms),
    ]);
  }

  // Page 6: baselines
  Widget _buildBaselinePage() {
    final selected = kFocusAreas.where(_selectedFocusAreas.contains).toList();
    return _scrollable([
      _headline('Your starting point'),
      const SizedBox(height: 40),
      for (final area in selected) ...[
        _baselineRow(area, _sliderLabels[area] ?? area),
        if (area == 'Digital Control') ...[
          const SizedBox(height: 16),
          _sectionLabel('Daily screen time'),
          const SizedBox(height: 16),
          _chipGrid(
            children: _screenTimeOptions.map((option) {
              return _FlowChip(
                label: option,
                selected: _screenTime == option,
                onTap: () => setState(() => _screenTime = option),
              );
            }).toList(),
          ),
        ],
        if (area == 'Sleep') ...[
          const SizedBox(height: 16),
          _sectionLabel('Sleep duration'),
          const SizedBox(height: 16),
          _chipGrid(
            children: _sleepOptions.map((option) {
              return _FlowChip(
                label: option,
                selected: _sleepHours == option,
                onTap: () => setState(() => _sleepHours = option),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
      ],
    ]);
  }

  Widget _baselineRow(String key, String label) {
    final value = _baselineDraft[key] ?? 5;
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: _kSub,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                activeTrackColor: _kAccent,
                inactiveTrackColor: _kBorder,
                thumbColor: _kAccent,
                overlayColor: _kAccent.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: value,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => setState(() => _baselineDraft[key] = v),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${value.round()}',
              textAlign: TextAlign.right,
              softWrap: false,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _kText,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  // Page 7: goals union over selected areas (at least one required)
  List<String> get _goalUnion {
    final out = <String>[];
    for (final area in kFocusAreas) {
      if (!_selectedFocusAreas.contains(area)) continue;
      for (final goal in kGoalsByArea[area] ?? const <String>[]) {
        if (!out.contains(goal)) out.add(goal);
      }
    }
    return out;
  }

  Widget _buildGoalsPage() {
    final goals = _goalUnion;
    return _scrollable([
      _headline('What do you want to accomplish?'),
      const SizedBox(height: 40),
      _chipGrid(
        children: [
          for (final goal in goals)
            _FlowChip(
              label: goal,
              selected: _selectedGoals.contains(goal),
              onTap: () {
                setState(() {
                  if (_selectedGoals.contains(goal)) {
                    _selectedGoals.remove(goal);
                  } else {
                    _selectedGoals.add(goal);
                  }
                });
              },
            ),
        ],
      ).animate().fadeIn(delay: 150.ms),
    ]);
  }
}

/// Chip matching the single-accent system: solid #5B5CFF fill with dark text
/// when selected, flat #14141B otherwise, >=48dp touch target.
class _FlowChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FlowChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_FlowChip> createState() => _FlowChipState();
}

class _FlowChipState extends State<_FlowChip>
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
  void didUpdateWidget(covariant _FlowChip oldWidget) {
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
            color: selected ? _kAccent : _kCard,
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
              color: selected ? _kBg : _kText,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps a PageView page with a subtle parallax translate + fade driven by
/// the page scroll position. Only the Opacity/Transform rebuild per frame;
/// [child] is cached.
class _ParallaxPage extends StatelessWidget {
  final PageController controller;
  final int index;
  final int currentPage;
  final Widget child;

  const _ParallaxPage({
    required this.controller,
    required this.index,
    required this.currentPage,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, cachedChild) {
        double pagePos = currentPage.toDouble();
        if (controller.hasClients && controller.position.haveDimensions) {
          pagePos = controller.page ?? pagePos;
        }
        final delta = (index - pagePos).clamp(-1.0, 1.0).toDouble();
        return Opacity(
          opacity: (1 - delta.abs() * 0.45).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(delta * 48, 0),
            child: cachedChild,
          ),
        );
      },
    );
  }
}

/// Staged analysis loader shown before results.
class _AnalyzingScreen extends StatefulWidget {
  final bool includeCustomStage;
  final Future<void> Function() onDone;

  const _AnalyzingScreen({
    required this.onDone,
    this.includeCustomStage = false,
  });

  @override
  State<_AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<_AnalyzingScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _baseStages = [
    'Analyzing goals',
    'Identifying focus areas',
    'Building programs',
    'Creating missions',
    'Setting progression',
  ];

  late final List<String> _stages = [
    ..._baseStages.take(3),
    if (widget.includeCustomStage) 'Building your custom programs',
    ..._baseStages.skip(3),
  ];

  late AnimationController _controller;
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    // Deliberately slow: 1200ms per stage, premium pacing.
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200 * _stages.length),
    );
    _controller.addListener(() {
      final s = (_controller.value * _stages.length).floor().clamp(0, _stages.length - 1);
      if (s != _stage) setState(() => _stage = s);
    });
    _controller.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) widget.onDone();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                strokeCap: StrokeCap.round,
                valueColor: AlwaysStoppedAnimation<Color>(_kAccent),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _stages[_stage],
                key: ValueKey(_stage),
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
    );
  }
}

// Results view listing the generated Strive Path programs
class _ResultScreen extends StatefulWidget {
  final List<Map<String, dynamic>> path;
  final Future<void> Function() onStart;
  final List<String> skippedTitles;
  final bool showAiRetry;

  const _ResultScreen({
    required this.path,
    required this.onStart,
    this.skippedTitles = const [],
    this.showAiRetry = false,
  });

  @override
  State<_ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<_ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.skippedTitles.isEmpty) return;
      AnimatedOverlay.showInfo(
        context,
        'Skipped: ${widget.skippedTitles.join(', ')}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.path;
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: SizedBox(
                height: 3,
                width: double.infinity,
                child: LinearProgressIndicator(
                  value: 1,
                  backgroundColor: _kCard,
                  valueColor: const AlwaysStoppedAnimation<Color>(_kAccent),
                  minHeight: 3,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Strive Path',
                      maxLines: 2,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                        color: _kText,
                      ),
                    ).animate().fadeIn(),
                    if (widget.showAiRetry) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.cloud_off_rounded,
                              size: 14, color: _kSub),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Custom programs failed to load. Retry later in Explore.',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: _kSub,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 40),
                    for (var i = 0; i < path.length; i++)
                      _pathRow(context, path[i],
                          isLast: i == path.length - 1, index: i),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: widget.onStart,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: _kAccent,
                      foregroundColor: _kBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      'Start Level 1',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _kBg,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 300.ms),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pathRow(BuildContext context, Map<String, dynamic> program,
      {required bool isLast, required int index}) {
    final title = program['title'] as String? ?? '';
    final days = program['days'] as int? ?? 0;
    final isAi = program['source'] == 'ai';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                    color: _kAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: _kBorder),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _kText,
                      ),
                    ),
                  ),
                  if (isAi) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.auto_awesome_rounded,
                        size: 13, color: _kAccent),
                  ],
                  const SizedBox(width: 12),
                  Text(
                    '$days days',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: _kSub,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate(delay: (150.ms + 90.ms * index)).fadeIn(duration: 350.ms);
  }
}

/// AI program generation for onboarding interests. Mirrors the app-wide
/// AI gateway convention (AppSecrets.aiUrl + x-app-token). Any network /
/// timeout / payload failure resolves as [AiGenerateResult.networkError]
/// so onboarding is never blocked.
class AiProgramService {
  AiProgramService._();

  static Future<AiGenerateResult> generate({
    required String token,
    required List<Map<String, String>> requests,
    required Map<String, dynamic> profile,
  }) async {
    try {
      const system =
          'You are Strive, a program designer for a personal growth app for '
          'students. Return ONLY strict JSON: an array of at most 6 programs, '
          'one per requested interest, each {"title": string (max 40 chars), '
          '"area": the given area tag exactly, "days": int 7-42, "missions": '
          'array of 4-8 {"title": string (max 60 chars, actionable daily task), '
          '"xp": int 10-50, "difficulty": "Easy"|"Medium"|"Hard"}}. No markdown, '
          'no commentary.';
      final user = jsonEncode({
        'requests': requests,
        'profile': profile,
      });

      final res = await http
          .post(
            Uri.parse(AppSecrets.aiUrl),
            headers: {
              'x-app-token': AppSecrets.appToken,
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': AppSecrets.aiModel,
              'messages': [
                {'role': 'system', 'content': system},
                {'role': 'user', 'content': user},
              ],
              'max_tokens': 1600,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (res.statusCode != 200) return const AiGenerateResult(networkError: true);
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        return const AiGenerateResult(networkError: true);
      }
      final message = (choices.first as Map)['message'] as Map<String, dynamic>?;
      final content = (message?['content'] ?? '').toString();
      final start = content.indexOf('[');
      final end = content.lastIndexOf(']');
      if (start < 0 || end <= start) return const AiGenerateResult();
      final List raw;
      try {
        raw = jsonDecode(content.substring(start, end + 1)) as List;
      } catch (_) {
        return const AiGenerateResult();
      }

      final programs = <Map<String, dynamic>>[];
      final rejected = <String>[];
      final seen = <String>{};
      for (var i = 0; i < raw.length && programs.length < 8; i++) {
        if (raw[i] is! Map) continue;
        final e = Map<String, dynamic>.from(raw[i] as Map);
        final title = (e['title'] ?? '').toString().trim();
        if (title.isEmpty) continue;
        final key = title.toLowerCase();
        if (seen.contains(key)) continue;
        seen.add(key);
        if (_ContentGuard.check(title) != null) {
          rejected.add(title);
          continue;
        }
        programs.add(_instanceFrom(e, i));
      }
      return AiGenerateResult(programs: programs, rejected: rejected);
    } catch (_) {
      return const AiGenerateResult(networkError: true);
    }
  }

  static Map<String, dynamic> _instanceFrom(Map<String, dynamic> e, int i) {
    final title = (e['title'] ?? '').toString().trim();
    final area = (e['area'] ?? 'Personal Growth').toString().trim();
    final missions = <Map<String, dynamic>>[
      for (final m in (e['missions'] as List? ?? const []))
        if (m is Map)
          {
            'title': (m['title'] ?? '').toString().trim(),
            'xp': ((m['xp'] as num?)?.toInt() ?? 20).clamp(5, 100),
            'difficulty': const ['Easy', 'Medium', 'Hard']
                    .contains(m['difficulty'])
                ? m['difficulty'] as String
                : 'Medium',
          },
    ];
    return {
      'id': 'ai_${DateTime.now().millisecondsSinceEpoch}_$i',
      'title': title,
      'area': area,
      'attr': kAreaToAttr[area] ?? 'growth',
      'difficulty': 'Medium',
      'days': ((e['days'] as num?)?.toInt() ?? 21).clamp(7, 42),
      'startDate': DateTime.now().toIso8601String(),
      'status': 'active',
      'doneMissionIdx': <int>[],
      'adapted': false,
      'completedAt': null,
      'why': 'Built around your interest: $title',
      'focusNote': null,
      'source': 'ai',
      'missions': missions,
    };
  }
}

class AiGenerateResult {
  final bool networkError;
  final List<Map<String, dynamic>> programs;
  final List<String> rejected;

  const AiGenerateResult({
    this.networkError = false,
    this.programs = const [],
    this.rejected = const [],
  });
}

/// Local defensive content check for user-typed and AI-generated strings.
class _ContentGuard {
  _ContentGuard._();

  static const List<String> _blockedWords = [
    'fuck', 'shit', 'bitch', 'bastard', 'slut', 'whore', 'rape',
    'porn', 'nude', 'sex', 'dick', 'pussy', 'nigg', 'kill myself',
  ];

  static String? check(String value) {
    final v = value.toLowerCase().trim();
    if (v.isEmpty) return 'Type something first';
    if (v.length > 40) return 'Keep it under 40 characters';
    if (RegExp(r'https?://|www\.').hasMatch(v)) {
      return 'Links are not allowed here';
    }
    for (final w in _blockedWords) {
      if (v.contains(w)) return 'That word is not allowed';
    }
    return null;
  }
}
