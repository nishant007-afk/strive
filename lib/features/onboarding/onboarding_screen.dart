import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/app_secrets.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import 'walkthrough_screen.dart';
import '../../core/services/content_guard.dart';
import '../../widgets/animated_overlay.dart';
import 'steps/basics_step.dart';
import 'steps/goals_step.dart';
import 'steps/baselines_step.dart';
import 'steps/preview_step.dart';

enum _AssessPhase { flow, analyzing, results }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalPages = 4;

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
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(message,
                        style: GoogleFonts.manrope(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500))),
                GestureDetector(
                  onTap: _removeErrorOverlay,
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 18),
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
    final reason = ContentGuard.reasonFor(raw);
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

  void _toggleFocusArea(String area) {
    setState(() {
      if (_selectedFocusAreas.contains(area)) {
        _selectedFocusAreas.remove(area);
        _struggles.remove(area);
      } else {
        _selectedFocusAreas.add(area);
      }
    });
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    _removeErrorOverlay();
    if (_currentPage == 0) {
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
    if (_currentPage == 1 && _selectedFocusAreas.isEmpty) {
      _showOverlayError('Please select at least one focus area');
      return;
    }
    if (_currentPage == 2 && _selectedGoals.isEmpty) {
      _showOverlayError('Pick at least one goal');
      return;
    }
    if (_currentPage < 3) {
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
        for (final area in _selectedFocusAreas)
          ...(_struggles[area] ?? const <String>[]),
      ];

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

  Map<String, dynamic> get _currentBaselines {
    final baselines = <String, dynamic>{
      for (final entry in _baselineDraft.entries)
        if (_selectedFocusAreas.contains(entry.key))
          entry.key: entry.value.round(),
    };
    if (_selectedFocusAreas.contains('Digital Control') &&
        _screenTime != null) {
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
            if (ContentGuard.reasonFor(title) != null) {
              skipped.add(title);
              continue;
            }
            accepted.add(p);
          }
          if (accepted.isNotEmpty) {
            // Catalog programs whose area is fully covered by an AI program
            // are dropped; AI instances are then appended.
            final aiAreas = <String>{
              for (final p in accepted) p['area'] as String
            };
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
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 20, 4),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    GestureDetector(
                      onTap: _goBack,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppThemeColors.card(context),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppThemeColors.border(context)),
                        ),
                        child: Icon(Icons.arrow_back_ios_new_rounded,
                            color: AppThemeColors.text(context), size: 16),
                      ),
                    )
                  else
                    const SizedBox(width: 40, height: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < _totalPages; i++)
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOut,
                              height: 4,
                              margin: EdgeInsets.only(
                                  right: i == _totalPages - 1 ? 0 : 6),
                              decoration: BoxDecoration(
                                color: i <= _currentPage
                                    ? AppColors.primaryLight
                                    : AppThemeColors.card(context),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${_pad(_currentPage + 1)} / ${_pad(_totalPages)}',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppThemeColors.textSecondary(context),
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
                    child: BasicsStep(
                      nameController: _nameController,
                      ageController: _ageController,
                      occupationController: _occupationController,
                      studentStatus: _studentStatus,
                      onStatusChanged: (v) =>
                          setState(() => _studentStatus = v),
                    ),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 1,
                    currentPage: _currentPage,
                    child: GoalsStep(
                      selectedFocusAreas: _selectedFocusAreas,
                      struggles: _struggles,
                      interests: _interests,
                      customInterests: _customInterests,
                      customController: _customInterestController,
                      hasInterest: _hasInterest,
                      onToggleFocus: _toggleFocusArea,
                      onToggleStruggle: (area, option) {
                        setState(() {
                          final picks =
                              _struggles.putIfAbsent(area, () => <String>{});
                          if (picks.contains(option)) {
                            picks.remove(option);
                          } else {
                            picks.add(option);
                          }
                        });
                      },
                      onToggleInterest: _toggleInterest,
                      onAddCustom: _addCustomInterest,
                    ),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 2,
                    currentPage: _currentPage,
                    child: BaselinesStep(
                      selectedAreas: kFocusAreas
                          .where(_selectedFocusAreas.contains)
                          .toList(),
                      baselineDraft: _baselineDraft,
                      screenTime: _screenTime,
                      sleepHours: _sleepHours,
                      goals: _goalUnion,
                      selectedGoals: _selectedGoals,
                      onBaselineChanged: (k, v) =>
                          setState(() => _baselineDraft[k] = v),
                      onScreenTimeChanged: (v) =>
                          setState(() => _screenTime = v),
                      onSleepChanged: (v) => setState(() => _sleepHours = v),
                      onToggleGoal: (g) => setState(() {
                        if (_selectedGoals.contains(g)) {
                          _selectedGoals.remove(g);
                        } else {
                          _selectedGoals.add(g);
                        }
                      }),
                    ),
                  ),
                  _ParallaxPage(
                    controller: _pageController,
                    index: 3,
                    currentPage: _currentPage,
                    child: PreviewStep(
                      name: _nameController.text.trim(),
                      studentStatus: _studentStatus,
                      focusAreas: _selectedFocusAreas,
                      strugglesCount: _flatStruggles.length,
                      interests: _interests,
                      baselines: _currentBaselines,
                      goals: _selectedGoals,
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: _solidButton(
                  _currentPage == 3 ? 'Build my path' : 'Continue',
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
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded,
                size: 18, color: Colors.white),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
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
      final s = (_controller.value * _stages.length)
          .floor()
          .clamp(0, _stages.length - 1);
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
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 18,
                    height: 2,
                    color: AppColors.primaryLight,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'BUILDING YOUR PATH',
                    style: GoogleFonts.manrope(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Shaping your\nStrive Path.',
                style: AppType.display(context),
              ),
              const SizedBox(height: 12),
              Text(
                'This takes a few seconds.',
                style: AppType.body(context).copyWith(
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 36),
              for (var i = 0; i < _stages.length; i++) _stageRow(i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stageRow(int index) {
    final done = index < _stage;
    final active = index == _stage;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.primary
                  : active
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: done || active
                    ? AppColors.primaryLight
                    : AppThemeColors.border(context),
              ),
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: Colors.white)
                  : active
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryLight),
                          ),
                        )
                      : Text(
                          '${index + 1}',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppThemeColors.textSecondary(context),
                          ),
                        ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: done
                    ? AppThemeColors.textSecondary(context)
                    : active
                        ? AppThemeColors.text(context)
                        : AppThemeColors.textSecondary(context)
                            .withValues(alpha: 0.55),
              ),
              child: Text(_stages[index]),
            ),
          ),
          if (done)
            const Icon(Icons.check_rounded, size: 15, color: Color(0xFF4C9A68)),
        ],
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
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 26),
                    ).animate().scale(
                        begin: const Offset(0.7, 0.7),
                        curve: Curves.easeOutBack),
                    const SizedBox(height: 20),
                    Text(
                      'Your Strive Path',
                      maxLines: 2,
                      softWrap: true,
                      style: AppType.h1(context),
                    ).animate().fadeIn(),
                    const SizedBox(height: 10),
                    Text(
                      '${path.length} programs ready. Every mission moves one attribute forward.',
                      style: AppType.bodySmall(context),
                    ).animate().fadeIn(delay: 80.ms),
                    if (widget.showAiRetry) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.cloud_off_rounded,
                              size: 14,
                              color: AppThemeColors.textSecondary(context)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Custom programs failed to load. Retry later in Explore.',
                              style: GoogleFonts.manrope(
                                fontSize: 12.5,
                                color: AppThemeColors.textSecondary(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 26),
                    for (var i = 0; i < path.length; i++)
                      _pathRow(context, path[i], index: i),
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
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Start Level 1',
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 18, color: Colors.white),
                      ],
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
      {required int index}) {
    final title = program['title'] as String? ?? '';
    final area = program['area'] as String? ?? '';
    final days = program['days'] as int? ?? 0;
    final isAi = program['source'] == 'ai';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              '${index + 1}',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryLight,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context),
                  ),
                ),
                if (area.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    area,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isAi)
            const Icon(Icons.auto_awesome_rounded,
                size: 13, color: AppColors.primaryLight),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppThemeColors.border(context).withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '$days d',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: (120.ms + 70.ms * index))
        .fadeIn(duration: 320.ms)
        .slideY(begin: 0.06, curve: Curves.easeOut);
  }
}

/// AI program generation for onboarding interests. Mirrors the app-wide
/// AI gateway convention (AppSecrets.aiUrl + user Bearer JWT). Any network /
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

      if (res.statusCode != 200)
        return const AiGenerateResult(networkError: true);
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        return const AiGenerateResult(networkError: true);
      }
      final message =
          (choices.first as Map)['message'] as Map<String, dynamic>?;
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
        if (ContentGuard.reasonFor(title) != null) {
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
            'difficulty':
                const ['Easy', 'Medium', 'Hard'].contains(m['difficulty'])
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
