import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';

class StriveLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showGlow;
  final double? rotation;
  final Duration? animationDuration;

  const StriveLogo({
    super.key,
    this.size = 100,
    this.borderRadius = 22,
    this.showGlow = true,
    this.rotation,
    this.animationDuration,
  });

  @override
  Widget build(BuildContext context) {
    final glowSize = size * 0.6;
    final logoSize = size * 0.5;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: AppColors.primaryButtonGradient,
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.electricIndigoGlowColor,
                  blurRadius: 50,
                  spreadRadius: 0,
                  offset: const Offset(0, 15),
                ),
                BoxShadow(
                  color: AppColors.vividVioletGlowColor,
                  blurRadius: 30,
                  spreadRadius: 0,
                  offset: const Offset(0, 8),
                ),
                // Inner glow
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.08),
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated glow ring behind logo
          if (showGlow && (rotation != null || animationDuration != null))
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.electricIndigo.withValues(alpha: 0.25),
                      blurRadius: 80,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(),
              ).scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.2, 1.2),
                duration: animationDuration ?? const Duration(milliseconds: 2000),
                curve: Curves.easeInOut,
              ),
            ),
          // Logo container
          Center(
            child: SizedBox(
              width: logoSize,
              height: logoSize * 0.6,
              child: Transform.rotate(
                angle: rotation ?? 0,
                child: CustomPaint(
                  painter: _StriveSPainter(glowColor: AppColors.primary),
                ),
              ),
            ),
          ),
          // Glass overlay (subtle reflection)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: const LinearGradient(
                  colors: [
                    Color(0x33FFFFFF),
                    Color(0x1AFFFFFF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StriveSPainter extends CustomPainter {
  final Color glowColor;

  _StriveSPainter({required this.glowColor});

  @override
  void paint(Canvas canvas, Size size) {
    // Create glow effect using shadow path
    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    // S curve path matching the Android icon
    path.moveTo(size.width * 0.82, size.height * 0.25);
    path.cubicTo(
      size.width * 0.82, size.height * 0.12,
      size.width * 0.68, size.height * 0.0,
      size.width * 0.5, size.height * 0.0,
    );
    path.lineTo(size.width * 0.2, size.height * 0.0);
    path.cubicTo(
      size.width * 0.08, size.height * 0.0,
      size.width * 0.0, size.height * 0.12,
      size.width * 0.0, size.height * 0.25,
    );
    path.lineTo(size.width * 0.0, size.height * 0.35);
    path.cubicTo(
      size.width * 0.0, size.height * 0.48,
      size.width * 0.12, size.height * 0.55,
      size.width * 0.3, size.height * 0.55,
    );
    path.lineTo(size.width * 0.8, size.height * 0.55);
    path.cubicTo(
      size.width * 0.95, size.height * 0.55,
      size.width * 1.0, size.height * 0.65,
      size.width * 1.0, size.height * 0.75,
    );
    path.lineTo(size.width * 1.0, size.height * 0.85);
    path.cubicTo(
      size.width * 1.0, size.height * 0.98,
      size.width * 0.88, size.height * 1.08,
      size.width * 0.7, size.height * 1.08,
    );
    path.lineTo(size.width * 0.35, size.height * 1.08);
    path.cubicTo(
      size.width * 0.18, size.height * 1.08,
      size.width * 0.08, size.height * 0.98,
      size.width * 0.08, size.height * 0.88,
    );

    // Draw the glow effect (secondary stroke)
    canvas.drawPath(path, glowPaint);

    // Main path with cleaner stroke
    final mainPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Slightly smaller within the tile, lifted a touch off the bottom.
    canvas.translate(size.width * 0.5, size.height * 0.5);
    canvas.scale(0.92, 0.92);
    canvas.translate(-size.width * 0.5, -size.height * 0.5);
    canvas.translate(0, -size.height * 0.04);

    canvas.drawPath(path, mainPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
