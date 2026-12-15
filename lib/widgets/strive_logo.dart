import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The Strive logo: a bold geometric S on the brand gradient tile.
///
/// This is the same vector mark used for the launcher/adaptive icons,
/// splash screens, favicon and website OG image (see assets/icon/), so
/// the S looks identical everywhere at any size.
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: AppColors.primaryButtonGradient,
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.electricIndigoGlowColor.withValues(alpha: 0.35),
                  blurRadius: 42,
                  spreadRadius: 0,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: AppColors.vividVioletGlowColor.withValues(alpha: 0.25),
                  blurRadius: 26,
                  spreadRadius: 0,
                  offset: const Offset(0, 7),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _StriveSPainter(rotation: rotation ?? 0),
      ),
    );
  }
}

/// Paints the shared Strive S mark (designed in a 512x512 space).
class _StriveSPainter extends CustomPainter {
  final double rotation;

  const _StriveSPainter({required this.rotation});

  Path _sPath(Size size) {
    double x(double v) => v * size.width;
    double y(double v) => v * size.height;
    final path = Path();
    path.moveTo(x(0.645), y(0.313));
    path.cubicTo(x(0.586), y(0.230), x(0.445), y(0.211), x(0.371), y(0.277));
    path.cubicTo(x(0.297), y(0.344), x(0.328), y(0.434), x(0.453), y(0.473));
    path.cubicTo(x(0.582), y(0.514), x(0.688), y(0.539), x(0.688), y(0.645));
    path.cubicTo(x(0.688), y(0.758), x(0.516), y(0.801), x(0.410), y(0.746));
    path.cubicTo(x(0.375), y(0.729), x(0.348), y(0.699), x(0.332), y(0.664));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * (76 / 512)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    if (rotation != 0) {
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(rotation);
      canvas.translate(-size.width / 2, -size.height / 2);
    }
    canvas.drawPath(_sPath(size), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StriveSPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
