import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The Strive logo: a white geometric S ribbon with a negative-space
/// arrow cut through its spine, on the electric-indigo primary tile.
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
        color: AppColors.electricIndigo,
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

/// Paints the shared Strive mark (designed in a 512x512 space): a smooth
/// S ribbon stroked in white, with an arrow-shaped cut through its
/// centre so the tile shows through as a rising arrow.
class _StriveSPainter extends CustomPainter {
  final double rotation;

  const _StriveSPainter({required this.rotation});

  Path _sPath(Size size) {
    double x(double v) => v * size.width;
    double y(double v) => v * size.height;
    final path = Path();
    path.moveTo(x(0.655), y(0.299));
    path.cubicTo(x(0.592), y(0.212), x(0.441), y(0.191), x(0.362), y(0.262));
    path.cubicTo(x(0.283), y(0.333), x(0.316), y(0.429), x(0.450), y(0.471));
    path.cubicTo(x(0.588), y(0.515), x(0.701), y(0.542), x(0.701), y(0.655));
    path.cubicTo(x(0.701), y(0.776), x(0.517), y(0.822), x(0.404), y(0.763));
    path.cubicTo(x(0.366), y(0.745), x(0.337), y(0.713), x(0.320), y(0.676));
    return path;
  }

  Path _polyPath(Size size, List<(double, double)> pts) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final p = Offset(pts[i].$1 * size.width, pts[i].$2 * size.height);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (rotation != 0) {
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(rotation);
      canvas.translate(-size.width / 2, -size.height / 2);
    }

    canvas.saveLayer(null, Paint());
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * (68 / 512)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_sPath(size), stroke);

    // Negative-space arrow cut (clears the glyph band in this layer).
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawPath(
      _polyPath(size, const [
        (0.234, 0.708),
        (0.622, 0.446),
        (0.583, 0.387),
        (0.195, 0.649)
      ]),
      clear,
    );
    canvas.drawPath(
      _polyPath(size, const [(0.675, 0.524), (0.769, 0.305), (0.530, 0.309)]),
      clear,
    );

    canvas.restore(); // layer
    canvas.restore(); // rotation
  }

  @override
  bool shouldRepaint(covariant _StriveSPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
