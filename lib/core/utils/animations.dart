import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/physics.dart';
import '../theme/app_colors.dart';

class AppAnimations {
  // Fade in from bottom
  static Widget fadeInUp(Widget child, {Duration? delay}) {
    return child
        .animate(delay: delay ?? 0.ms)
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.1, end: 0, duration: 500.ms);
  }

  // Fade in from right
  static Widget fadeInRight(Widget child, {Duration? delay}) {
    return child
        .animate(delay: delay ?? 0.ms)
        .fadeIn(duration: 400.ms)
        .slideX(begin: 0.1, end: 0, duration: 400.ms);
  }

  // Scale in
  static Widget scaleIn(Widget child, {Duration? delay}) {
    return child.animate(delay: delay ?? 0.ms).scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }

  // Shimmer effect
  static Widget shimmer(Widget child, {Duration? delay}) {
    return child.animate(delay: delay ?? 0.ms).shimmer(
        duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.15));
  }

  // Pulse animation
  static Widget pulse(Widget child, {Duration? delay}) {
    return child.animate(delay: delay ?? 0.ms).then().scale(
          begin: const Offset(1, 1),
          end: const Offset(1.05, 1.05),
          duration: 300.ms,
          curve: Curves.easeInOut,
        );
  }

  // Staggered list animation
  static List<Widget> staggeredList(
    List<Widget> children, {
    Duration startDelay = const Duration(milliseconds: 0),
    Duration staggerDelay = const Duration(milliseconds: 80),
  }) {
    return children.asMap().entries.map((entry) {
      return entry.value
          .animate(delay: startDelay + (staggerDelay * entry.key))
          .fadeIn(duration: 400.ms)
          .slideY(begin: 0.05, end: 0, duration: 400.ms);
    }).toList();
  }

  // Success check animation
  static Widget successCheck({VoidCallback? onComplete}) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(
        Icons.check_rounded,
        color: Colors.white,
        size: 40,
      ),
    ).animate().scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          duration: 500.ms,
          curve: Curves.elasticOut,
        );
  }

  // XP gain floating text
  static Widget xpGain(int amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: 10,
          ),
        ],
      ),
      child: Text(
        '+$amount XP',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    )
        .animate()
        .fadeIn()
        .slideY(begin: 0.5, end: 0)
        .then(delay: 500.ms)
        .fadeOut();
  }

  // Level up overlay
  static Widget levelUp(int newLevel) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_rounded, size: 60).animate().scale(
                begin: const Offset(0, 0),
                duration: 600.ms,
                curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text(
              'LEVEL UP!',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                foreground: Paint()
                  ..shader = AppColors.xpGradient.createShader(
                    const Rect.fromLTWH(0, 0, 300, 50),
                  ),
              ),
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
            const SizedBox(height: 10),
            Text(
              'Level $newLevel',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms)
                .scale(begin: const Offset(0.5, 0.5)),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  // Confetti burst
  static Widget confetti() {
    return IgnorePointer(
      child: Stack(
        children: List.generate(30, (index) {
          final random = index % 3;
          final color =
              [AppColors.primary, AppColors.accent, AppColors.warning][random];
          return Positioned(
            left: (index * 40.0) % 400,
            top: -20,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            )
                .animate(
                  delay: Duration(milliseconds: index * 30),
                )
                .slideY(
                  begin: 0,
                  end: 3 + (index % 5) * 0.5,
                  duration: Duration(milliseconds: 800 + index * 50),
                  curve: Curves.easeOut,
                )
                .fadeOut(
                  delay: Duration(milliseconds: 400 + index * 30),
                  duration: 400.ms,
                ),
          );
        }),
      ),
    );
  }

  // Haptic feedback helpers
  static void lightHaptic() => HapticFeedback.lightImpact();
  static void mediumHaptic() => HapticFeedback.mediumImpact();
  static void heavyHaptic() => HapticFeedback.heavyImpact();
  static void selectionHaptic() => HapticFeedback.selectionClick();

  // TACTILE WRAPPER WIDGETS
  // ────────────────────────────────────────────────────────────────
  /// Wraps any widget with a tactile scale-down animation and haptic feedback.
  /// Use for any interactive element that should feel physical.
  static Widget tactileWrapper({
    required Widget child,
    required VoidCallback onTap,
    double minScale = 0.95,
    Duration animationDuration = const Duration(milliseconds: 120),
    Curve scaleCurve = Curves.easeInOut,
    Curve bounceCurve = Curves.easeOut,
    bool enableHaptic = true,
    String? semanticLabel,
  }) {
    return _TactileWrapper(
      child: child,
      onTap: onTap,
      minScale: minScale,
      animationDuration: animationDuration,
      scaleCurve: scaleCurve,
      bounceCurve: bounceCurve,
      enableHaptic: enableHaptic,
      semanticLabel: semanticLabel,
    );
  }

  /// Wraps any widget with a bounce physics animation (like iOS home row icons).
  /// The widget bounces up on tap, then settles with a gentle bounce.
  static Widget bounceWrapper({
    required Widget child,
    required VoidCallback onTap,
    double maxScale = 1.08,
    double bounceScale = 1.05,
    Duration animationDuration = const Duration(milliseconds: 200),
    SpringDescription? spring,
    bool enableHaptic = true,
  }) {
    return _BounceWrapper(
      child: child,
      onTap: onTap,
      maxScale: maxScale,
      bounceScale: bounceScale,
      animationDuration: animationDuration,
      spring: spring ??
          const SpringDescription(
            mass: 1.0,
            stiffness: 300.0,
            damping: 12.0,
          ),
      enableHaptic: enableHaptic,
    );
  }

  /// Creates a staggered fade-in grid layout for lists or collections.
  /// Each item fades in with a sliding animation, staggered by row/column.
  static List<Widget> staggeredGridAnimation(
    List<Widget> children, {
    int columns = 2,
    Duration startDelay = const Duration(milliseconds: 100),
    Duration staggerDelay = const Duration(milliseconds: 100),
    double slideOffset = 0.02,
  }) {
    return children.asMap().entries.map((entry) {
      final index = entry.key;
      final row = index ~/ columns;
      final column = index % columns;
      final delay =
          startDelay + (staggerDelay * row) + staggerDelay * (column / columns);

      return entry.value
          .animate(delay: delay)
          .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic)
          .slideX(
            begin: (column % 2 == 0 ? -slideOffset : slideOffset) * 0.5,
            end: 0,
            duration: 500.ms,
            curve: Curves.easeOutCubic,
          )
          .slideY(
            begin: slideOffset * 0.3,
            end: 0,
            duration: 500.ms,
            curve: Curves.easeOutCubic,
          );
    }).toList();
  }

  /// Wraps a widget with a glowing pulsing effect (for premium actions).
  static Widget glowPulse(
    Widget child, {
    Color glowColor = AppColors.electricIndigo,
    double glowRadius = 12.0,
    Duration pulseDuration = const Duration(milliseconds: 2000),
    double minOpacity = 0.15,
    double maxOpacity = 0.4,
  }) {
    return child.animate(onPlay: (controller) => controller.repeat()).shimmer(
          delay: 0.ms,
          duration: pulseDuration,
          color: glowColor.withValues(alpha: maxOpacity),
          angle: -0.05,
          size: glowRadius * 0.2,
        );
  }

  /// Creates a shimmer loading skeleton (more premium version).
  static Widget shimmerLoading({
    double width = double.infinity,
    double height = 20,
    double borderRadius = 8,
    Color baseColor = const Color(0xFF1A1A2E),
    Color highlightColor = const Color(0xFF2A2A3E),
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: baseColor,
      ),
    ).animate(onPlay: (controller) => controller.repeat()).shimmer(
          delay: 0.ms,
          duration: 1200.ms,
          color: highlightColor,
          angle: 0.1,
          size: 0.5,
        );
  }

  // Animated counter
  static Widget animatedCounter(
    int value, {
    TextStyle? style,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: duration,
      builder: (context, value, child) {
        return Text(
          '$value',
          style: style,
        );
      },
    );
  }

  // Animated container with color transition
  static Widget colorTransition({
    required Widget child,
    required Color color,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return AnimatedContainer(
      duration: duration,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

// ────────────────────────────────────────────────────────────────
// PRIVATE TACTILE WRAPPER IMPLEMENTATION
// ────────────────────────────────────────────────────────────────

class _TactileWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double minScale;
  final Duration animationDuration;
  final Curve scaleCurve;
  final Curve bounceCurve;
  final bool enableHaptic;
  final String? semanticLabel;

  const _TactileWrapper({
    required this.child,
    required this.onTap,
    this.minScale = 0.95,
    this.animationDuration = const Duration(milliseconds: 120),
    this.scaleCurve = Curves.easeInOut,
    this.bounceCurve = Curves.easeOut,
    this.enableHaptic = true,
    this.semanticLabel,
  });

  @override
  State<_TactileWrapper> createState() => _TactileWrapperState();
}

class _TactileWrapperState extends State<_TactileWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.minScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.scaleCurve,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enableHaptic) {
      HapticFeedback.lightImpact();
    }
    _controller.forward();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse().then((_) {
      if (!_isPressed) return;
      setState(() => _isPressed = false);
      widget.onTap();
    });
  }

  void _handleTapCancel() {
    _controller.reverse();
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    Widget child = GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );

    if (widget.semanticLabel != null) {
      child = Semantics(
        label: widget.semanticLabel,
        button: true,
        child: child,
      );
    }

    return child;
  }
}

// ────────────────────────────────────────────────────────────────
// PRIVATE BOUNCE WRAPPER IMPLEMENTATION
// ────────────────────────────────────────────────────────────────

class _BounceWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double maxScale;
  final double bounceScale;
  final Duration animationDuration;
  final SpringDescription spring;
  final bool enableHaptic;

  const _BounceWrapper({
    required this.child,
    required this.onTap,
    this.maxScale = 1.08,
    this.bounceScale = 1.05,
    this.animationDuration = const Duration(milliseconds: 200),
    required this.spring,
    this.enableHaptic = true,
  });

  @override
  State<_BounceWrapper> createState() => _BounceWrapperState();
}

class _BounceWrapperState extends State<_BounceWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: widget.maxScale)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: widget.maxScale, end: widget.bounceScale)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: widget.bounceScale, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 30,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.enableHaptic) {
      HapticFeedback.mediumImpact();
    }
    _controller.forward(from: 0).then((_) {
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
