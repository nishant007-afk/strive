import 'package:flutter/material.dart';

/// The Strive logo: a flat-cut segmented S ribbon in solid white
/// on the electric-indigo primary tile.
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
        color: const Color(0xFF5B5CFF),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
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

/// Paints the shared Strive S ribbon (designed in a 512x512 space):
/// two flat-ended segments with a centre slash gap, stroked in solid white.
class _StriveSPainter extends CustomPainter {
  final double rotation;

  const _StriveSPainter({required this.rotation});

  Path _sPath(Size size) {
    double x(double v) => v * size.width;
    double y(double v) => v * size.height;
    final path = Path();
    // Top segment
    path.moveTo(x(0.674), y(0.303));
    path.cubicTo(x(0.596), y(0.211), x(0.439), y(0.195), x(0.361), y(0.270));
    path.cubicTo(x(0.289), y(0.344), x(0.322), y(0.438), x(0.453), y(0.477));
    path.cubicTo(x(0.480), y(0.484), x(0.504), y(0.490), x(0.523), y(0.496));
    // Bottom segment (after the slash gap)
    path.moveTo(x(0.563), y(0.516));
    path.cubicTo(x(0.641), y(0.535), x(0.703), y(0.570), x(0.703), y(0.654));
    path.cubicTo(x(0.703), y(0.766), x(0.523), y(0.816), x(0.414), y(0.758));
    path.cubicTo(x(0.379), y(0.738), x(0.348), y(0.707), x(0.328), y(0.668));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * (66 / 512)
      ..strokeCap = StrokeCap.butt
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
