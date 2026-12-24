import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_layout.dart';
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
      tween: Tween<double>(
          begin: _displayed.toDouble(), end: widget.value.toDouble()),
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

  /// Optional centre overrides. When [centerText] is set it replaces the XP
  /// counter, so a caller can show a fraction (e.g. quests done / total)
  /// matching the arc instead of mixing two metrics in one ring.
  final String? centerText;
  final String? centerLabel;

  const DailyRing({
    super.key,
    required this.pct,
    required this.xpToday,
    this.size = 148,
    this.level,
    this.showGlow = true,
    this.centerText,
    this.centerLabel,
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
          // Ring container (flat premium ring, no glow)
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
                          color: AppThemeColors.border(context)
                              .withValues(alpha: 0.3),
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
              if (centerText != null)
                Text(
                  centerText!,
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppThemeColors.text(context),
                  ),
                )
              else
                AnimatedCounter(
                  value: xpToday,
                  style: GoogleFonts.manrope(
                    fontSize: size >= 170 ? 40 : 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppThemeColors.text(context),
                  ),
                ).animate().fadeIn(duration: 400.ms),
              if (level != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        AppThemeColors.border(context).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color:
                          AppThemeColors.border(context).withValues(alpha: 0.1),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    'LV $level',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textSecondary(context),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 1),
              Text(
                centerLabel ?? 'XP today',
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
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

    // Main ring (flat solid accent, no glow/shader)
    final sweepPaint = Paint()
      ..color = color1
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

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
