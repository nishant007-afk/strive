import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_layout.dart';

class LevelUpAnimation extends StatefulWidget {
  final int newLevel;
  final VoidCallback? onComplete;
  const LevelUpAnimation({super.key, required this.newLevel, this.onComplete});

  @override
  State<LevelUpAnimation> createState() => _LevelUpAnimationState();
}

class _LevelUpAnimationState extends State<LevelUpAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut)));
    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3)));
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnim.value,
          child: Transform.scale(
            scale: _scaleAnim.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              decoration: BoxDecoration(
                gradient: AppColors.primaryButtonGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricIndigo.withValues(alpha: 0.5),
                    blurRadius: 40,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.workspace_premium_rounded,
                        color: Colors.white, size: 32),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0, 0),
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      )
                      .then()
                      .fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  Text(
                    'LEVEL UP!',
                    style: GoogleFonts.manrope(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                  const SizedBox(height: 6),
                  Text(
                    'Level ${widget.newLevel}',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 500.ms)
                      .scale(begin: const Offset(0.8, 0.8)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AchievementUnlockAnimation extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onComplete;
  const AchievementUnlockAnimation(
      {super.key, required this.title, required this.icon, this.onComplete});

  @override
  State<AchievementUnlockAnimation> createState() =>
      _AchievementUnlockAnimationState();
}

class _AchievementUnlockAnimationState extends State<AchievementUnlockAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000));
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        return Opacity(
          opacity: progress < 0.8
              ? (progress * 2).clamp(0.0, 1.0)
              : ((1.0 - progress) * 5).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: progress < 0.2
                ? Curves.elasticOut.transform(progress * 5)
                : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.mintEmerald,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 24),
                  ).animate().scale(
                        begin: const Offset(0, 0),
                        duration: 400.ms,
                        curve: Curves.elasticOut,
                      ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Achievement Unlocked',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ).animate().fadeIn(delay: 200.ms),
                      Text(
                        widget.title,
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class XpCounterAnimation extends StatefulWidget {
  final int xpAmount;
  final VoidCallback? onComplete;
  const XpCounterAnimation(
      {super.key, required this.xpAmount, this.onComplete});

  @override
  State<XpCounterAnimation> createState() => _XpCounterAnimationState();
}

class _XpCounterAnimationState extends State<XpCounterAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = Curves.easeOut.transform(_controller.value);
        final currentXp =
            (widget.xpAmount * progress).ceil().clamp(1, widget.xpAmount);
        final opacity = _controller.value < 0.7
            ? 1.0
            : ((1.0 - _controller.value) / 0.3).clamp(0.0, 1.0);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, -20 * progress),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.primaryButtonGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricIndigo.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                '+$currentXp XP',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: Colors.white,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class GoalCompletedAnimation extends StatefulWidget {
  final String goalName;
  final VoidCallback? onComplete;
  const GoalCompletedAnimation(
      {super.key, required this.goalName, this.onComplete});

  @override
  State<GoalCompletedAnimation> createState() => _GoalCompletedAnimationState();
}

class _GoalCompletedAnimationState extends State<GoalCompletedAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3500));
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        return Opacity(
          opacity:
              progress < 0.8 ? 1.0 : ((1.0 - progress) / 0.2).clamp(0.0, 1.0),
          child: Center(
            child: Transform.scale(
              scale: progress < 0.2
                  ? Curves.elasticOut.transform(progress * 5)
                  : 1.0,
              child: Container(
                padding: const EdgeInsets.all(36),
                decoration: BoxDecoration(
                  color: AppColors.mintEmerald,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 0.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.celebration_rounded,
                          color: Colors.white, size: 44),
                    ).animate().scale(
                          begin: const Offset(0, 0),
                          duration: 600.ms,
                          curve: Curves.elasticOut,
                        ),
                    const SizedBox(height: 20),
                    Text(
                      'GOAL COMPLETED',
                      style: GoogleFonts.manrope(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
                    const SizedBox(height: 10),
                    Text(
                      widget.goalName,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .scale(begin: const Offset(0.9, 0.9)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

void showLevelUpOverlay(BuildContext context, int newLevel) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Center(
            child: LevelUpAnimation(
              newLevel: newLevel,
              onComplete: () => entry.remove(),
            ),
          ));
  overlay.insert(entry);
}

void showAchievementOverlay(BuildContext context, String title, IconData icon) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Positioned(
            top: MediaQuery.of(context).padding.top + 60,
            left: 32,
            right: 32,
            child: AchievementUnlockAnimation(
              title: title,
              icon: icon,
              onComplete: () => entry.remove(),
            ),
          ));
  overlay.insert(entry);
}

void showXpOverlay(BuildContext context, int xp) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Positioned(
            top: MediaQuery.of(context).size.height * 0.55,
            left: 0,
            right: 0,
            child: Center(
              child: XpCounterAnimation(
                xpAmount: xp,
                onComplete: () => entry.remove(),
              ),
            ),
          ));
  overlay.insert(entry);
}

void showGoalCompletedOverlay(BuildContext context, String name) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => GoalCompletedAnimation(
            goalName: name,
            onComplete: () => entry.remove(),
          ));
  overlay.insert(entry);
}
