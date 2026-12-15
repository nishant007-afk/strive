import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The Strive logo: a bold italic S with a diagonal slash cut,
/// in solid white on the electric-indigo primary tile.
///
/// This is the same mark used for the launcher/adaptive icons,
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

/// Paints the shared Strive mark: a heavy italic S with a diagonal
/// slash cut through its middle (drawn in an isolated layer so the
/// cut reveals the tile underneath).
class _StriveSPainter extends CustomPainter {
  final double rotation;

  const _StriveSPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (rotation != 0) {
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(rotation);
      canvas.translate(-size.width / 2, -size.height / 2);
    }

    canvas.saveLayer(null, Paint());

    final tp = TextPainter(
      text: TextSpan(
        text: 'S',
        style: TextStyle(
          color: Colors.white,
          fontSize: size.width * 0.80,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: size.width);
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2 - size.height * 0.012,
      ),
    );

    // Diagonal slash cut (clears the glyph band, tile shows through).
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.47);
    canvas.rotate(-0.2443); // -14 degrees
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 1.6,
        height: size.height * 0.055,
      ),
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    canvas.restore(); // layer
    canvas.restore(); // rotation
  }

  @override
  bool shouldRepaint(covariant _StriveSPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
