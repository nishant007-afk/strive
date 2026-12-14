import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme_colors.dart';

class AnimatedCounter extends StatefulWidget {
  final int value;
  final TextStyle? style;

  const AnimatedCounter({super.key, required this.value, this.style});

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> {
  late int _displayed;

  @override
  void initState() {
    super.initState();
    _displayed = widget.value;
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _displayed = oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: _displayed.toDouble(), end: widget.value.toDouble()),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      onEnd: () => _displayed = widget.value,
      builder: (context, v, _) {
        return Text(
          '${v.round()}',
          style: widget.style,
        );
      },
    );
  }
}

class DailyRing extends StatelessWidget {
  final double pct;
  final int xpToday;
  final double size;
  final int? level;
  final bool showGlow;

  const DailyRing({
    super.key,
    required this.pct,
    required this.xpToday,
    this.size = 148,
    this.level,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = pct.isFinite ? pct.clamp(0.0, 1.0) : 0.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring (glass effect)
          if (showGlow)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0x4D4F46E5), // Electric Indigo
                    Color(0x338B5CF6), // Vivid Violet
                    Color(0x3310B981), // Mint Emerald
                  ],
                  center: Alignment.center,
                  radius: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricIndigoGlowColor,
                    blurRadius: 30,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: AppColors.vividVioletGlowColor,
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(
              delay: 0.ms,
              duration: 3000.ms,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          // Ring container
          SizedBox(
            width: size,
            height: size,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: clamped),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background track
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppThemeColors.border(context).withValues(alpha: 0.3),
                          width: 8,
                        ),
                      ),
                    ),
                    // Sweeping gradient ring
                    SizedBox(
                      width: size,
                      height: size,
                      child: CustomPaint(
                        painter: _SweepRingPainter(
                          progress: v,
                          size: size,
                          color1: AppColors.electricIndigo,
                          color2: AppColors.vividViolet,
                          color3: AppColors.mintEmerald,
                          strokeWidth: 8,
                          showGlow: showGlow,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Center content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // XP counter with subtle scale animation
              AnimatedCounter(
                value: xpToday,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: size >= 170 ? 40 : 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppThemeColors.text(context),
                  foreground: showGlow
                      ? (Paint()
                        ..shader = AppColors.xpGradient.createShader(
                          Rect.fromLTWH(0, 0, size * 0.6, size * 0.6),
                        ))
                      : null,
                ),
              ).animate().fadeIn(duration: 400.ms),
              if (level != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppThemeColors.border(context).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppThemeColors.border(context).withValues(alpha: 0.1),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    'LV $level',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 3),
              Text(
                'XP TODAY',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: AppThemeColors.textTertiary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Custom painter for the sweeping gradient ring
class _SweepRingPainter extends CustomPainter {
  final double progress;
  final double size;
  final Color color1;
  final Color color2;
  final Color color3;
  final double strokeWidth;
  final bool showGlow;

  _SweepRingPainter({
    required this.progress,
    required this.size,
    required this.color1,
    required this.color2,
    required this.color3,
    required this.strokeWidth,
    required this.showGlow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;

    // Calculate sweep angle
    final sweepAngle = progress * 360;

    // Glow paint (behind the ring)
    if (showGlow) {
      final glowPaint = Paint()
        ..color = AppColors.electricIndigo.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 2
        ..strokeCap = StrokeCap.round;

      final path = Path()
        ..addArc(
          Rect.fromCircle(center: center, radius: radius),
          -1.5708, // -90° (top)
          6.2832, // Full circle
        );

      canvas.drawPath(path, glowPaint);
    }

    // Main sweeping gradient ring
    final sweepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Create gradient shader
    final gradient = SweepGradient(
      colors: [color1, color2, color3, color1],
      startAngle: -1.5708,
      endAngle: -1.5708 + (6.2832 * progress),
    ).createShader(
      Rect.fromCircle(center: center, radius: radius),
    );

    sweepPaint.shader = gradient;

    // Draw the ring
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      sweepAngle * 0.0174533, // Convert degrees to radians
      false,
      sweepPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SweepRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.size != size ||
      oldDelegate.showGlow != showGlow;
}
