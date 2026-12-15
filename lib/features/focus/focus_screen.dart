import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/constants/app_constants.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/action_feedback.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  int _selectedDuration = 25 * 60; // 25 minutes in seconds
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isBreak = false;
  int _sessionsCompleted = 0;
  int _totalFocusMinutes = 0;

  String _selectedMode = 'Pomodoro';
  final Set<String> _promptedQuestIds = <String>{};

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _onTimerComplete();
        }
      });
    });
    setState(() => _isRunning = true);
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _isBreak
          ? AppConstants.breakDuration * 60
          : _selectedDuration;
      _isRunning = false;
    });
  }

  void _onTimerComplete() => _endSession(natural: true);

  void _onSkip() => _endSession(natural: false);

  void _endSession({required bool natural}) {
    _timer?.cancel();
    setState(() => _isRunning = false);

    if (!_isBreak) {
      final minutes = (_selectedDuration / 60).round();
      _sessionsCompleted++;
      _totalFocusMinutes += minutes;

      // Start break
      _isBreak = true;
      _remainingSeconds = _sessionsCompleted % 4 == 0
          ? AppConstants.longBreakDuration * 60
          : AppConstants.breakDuration * 60;

      if (natural) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _maybePromptFocusQuest(minutes);
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Focus session complete! Time for a break '),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      // Break over, back to focus
      _isBreak = false;
      _remainingSeconds = _selectedDuration;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Break over! Ready to focus? '),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  Future<void> _maybePromptFocusQuest(int minutes) async {
    final titleRe = RegExp(r'(study|homework|exam|assignment|chapter|revis|read)',
        caseSensitive: false);
    const attrs = {'academics', 'productivity', 'knowledge'};
    Map<String, dynamic>? candidate;
    try {
      for (final q in context.read<AppState>().todayQuests) {
        if (q['kind'] != 'task') continue;
        final id = q['id'] as String?;
        if (id == null || _promptedQuestIds.contains(id)) continue;
        final attr = q['attr'] as String? ?? '';
        final title = q['title'] as String? ?? '';
        if (attrs.contains(attr) || titleRe.hasMatch(title)) {
          candidate = q;
          break;
        }
      }
    } catch (_) {
      return;
    }
    if (candidate == null || !mounted) return;
    _promptedQuestIds.add(candidate['id'] as String);
    final xp = (candidate['xp'] as num?)?.toInt() ?? 0;
    final questTitle = candidate['title'] as String? ?? 'quest';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Log $minutes min focus?'),
        content: Text('Mark "$questTitle" complete? +$xp XP'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AppState>().completeQuest(candidate);
    if (!mounted) return;
    showXpOverlay(context, xp);
  }

  String _formatTime(int seconds) {
    final mins = (seconds / 60).floor();
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress =>
      1 - (_remainingSeconds / (_isBreak ? AppConstants.breakDuration * 60 : _selectedDuration));

  int get _cycleDotsDone {
    if (_sessionsCompleted <= 0) return 0;
    final m = _sessionsCompleted % 4;
    return m == 0 ? 4 : m;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isBreak
          ? const Color(0xFF0A1A0F)
          : AppThemeColors.background(context),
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {
                _timer?.cancel();
                Navigator.pop(context);
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text(
          _isBreak ? 'Recovery Time' : 'Focus Mode',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppThemeColors.text(context),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mode selector — underline tabs
              if (!_isRunning && !_isBreak) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppThemeColors.border(context)
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: ['Pomodoro', 'Deep Work'].map((mode) {
                      final isSelected = _selectedMode == mode;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              _selectedMode = mode;
                              if (mode == 'Pomodoro') {
                                _selectedDuration = 25 * 60;
                              } else {
                                _selectedDuration = 60 * 60;
                              }
                              _remainingSeconds = _selectedDuration;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              mode,
                              softWrap: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppThemeColors.textSecondary(context),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 36),
              ],

              // Giant timer numerals
              Center(
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: _progress),
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      builder: (context, value, _) {
                        final pct = (value.clamp(0.0, 1.0) * 100).round();
                        return SizedBox(
                          width: 196,
                          height: 196,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: CircularProgressIndicator(
                                  value: value.clamp(0.0, 1.0),
                                  strokeWidth: 10,
                                  backgroundColor:
                                      AppThemeColors.border(context),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      _isBreak
                                          ? AppColors.success
                                          : AppColors.primary),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatTime(_remainingSeconds),
                                    softWrap: false,
                                    maxLines: 1,
                                    style: GoogleFonts.poppins(
                                      fontSize: 46,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.5,
                                      height: 1.0,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                      color: _isBreak
                                          ? AppColors.success
                                          : AppThemeColors.text(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${pct.toString().padLeft(2, '0')}%',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                      color:
                                          AppThemeColors.textTertiary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ).animate(delay: 80.ms).fadeIn(duration: 500.ms).slideY(
                        begin: -0.12, end: 0, duration: 500.ms),
                    const SizedBox(height: 14),
                    Text(
                      _isBreak
                          ? 'Step away. Breathe.'
                          : (_isRunning
                              ? 'Eyes on the clock. Do the work.'
                              : 'One session. Start it.'),
                      softWrap: true,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.4,
                        color: AppThemeColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Session dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 4; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _cycleDotsDone
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 44),

              // Full-width start button
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _isRunning ? _pauseTimer() : _startTimer();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isBreak
                        ? AppColors.success
                        : AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        AppColors.primary.withValues(alpha: 0.6),
                    elevation: 0,
                    shadowColor: (_isBreak ? AppColors.success : AppColors.primary)
                        .withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                  ),
                  child: Text(
                    _isRunning
                        ? 'Pause'
                        : (_isBreak ? 'Resume break' : 'Start session'),
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ).animate(delay: 160.ms).fadeIn(duration: 420.ms).slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 420.ms,
                    curve: Curves.easeOut,
                  ),

              // Reset / skip controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildControlButton(
                    context,
                    icon: Icons.refresh_rounded,
                    tooltip: 'Reset timer',
                    onTap: _resetTimer,
                    size: 48,
                  ),
                  const SizedBox(width: 48),
                  _buildControlButton(
                    context,
                    icon: Icons.skip_next_rounded,
                    tooltip: 'Skip to next phase',
                    onTap: _onSkip,
                    size: 48,
                  ),
                ],
              ).animate(delay: 240.ms).fadeIn(duration: 420.ms),

              // Duration selector
              if (!_isRunning && !_isBreak) ...[
                const SizedBox(height: AppLayout.sectionGap),
                Text('Duration',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: AppLayout.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: AppConstants.pomodoroDurations.map((d) {
                    final isSelected = _selectedDuration == d * 60;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() {
                          _selectedDuration = d * 60;
                          _remainingSeconds = d * 60;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        constraints: const BoxConstraints(
                            minWidth: 56, minHeight: 48),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppThemeColors.card(context),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppThemeColors.border(context),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${d}m',
                          softWrap: true,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppThemeColors.textSecondary(context),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppLayout.sectionGap),

              // Inline stats card
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                child: Row(
                  children: [
                    _buildFocusStat(
                        context, '$_sessionsCompleted', 'SESSIONS'),
                    _buildFocusStat(
                        context,
                        '${(_totalFocusMinutes / 60).toStringAsFixed(1)}h',
                        'FOCUS TIME'),
                    _buildFocusStat(
                        context, '$_sessionsCompleted', 'STREAK'),
                  ],
                ),
              ).animate(delay: 320.ms).fadeIn(duration: 420.ms).slideY(
                    begin: 0.1,
                    end: 0,
                    duration: 420.ms,
                    curve: Curves.easeOut,
                  ),
              const SizedBox(height: AppLayout.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required double size,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppThemeColors.card(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppThemeColors.border(context), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon,
              color: AppThemeColors.textSecondary(context), size: 22),
        ),
      ),
    );
  }

  Widget _buildFocusStat(BuildContext context, String value, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.0,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: 5),
          Text(label,
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }
}
