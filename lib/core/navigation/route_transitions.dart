import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';

class SlideUpRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  SlideUpRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              _MaterialPage(child: page),
          opaque: true,
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final inSlide =
                Tween(begin: const Offset(0.10, 0), end: Offset.zero)
                    .chain(CurveTween(curve: Curves.easeOutCubic));
            final outSlide =
                Tween(begin: Offset.zero, end: const Offset(-0.06, 0))
                    .chain(CurveTween(curve: Curves.easeOutCubic));
            final fade = Tween(begin: 0.0, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOut));
            return SlideTransition(
              position: secondaryAnimation.drive(outSlide),
              child: FadeTransition(
                opacity: animation.drive(fade),
                child: SlideTransition(
                  position: animation.drive(inSlide),
                  child: child,
                ),
              ),
            );
          },
        );
}

class FadeRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  FadeRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              _MaterialPage(child: page),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fade = Tween(begin: 0.0, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOut));
            return FadeTransition(opacity: animation.drive(fade), child: child);
          },
          transitionDuration: const Duration(milliseconds: 240),
          opaque: true,
        );
}

class ScaleRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  ScaleRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              _MaterialPage(child: page),
          transitionDuration: const Duration(milliseconds: 300),
          opaque: true,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scale = Tween(begin: 0.98, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOutCubic));
            final fade = Tween(begin: 0.0, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOut));
            return ScaleTransition(
              scale: animation.drive(scale),
              child:
                  FadeTransition(opacity: animation.drive(fade), child: child),
            );
          },
        );
}

class _MaterialPage extends StatelessWidget {
  final Widget child;
  const _MaterialPage({required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppThemeColors.background(context),
      child: Material(
        type: MaterialType.canvas,
        color: AppThemeColors.background(context),
        elevation: 0,
        child: child,
      ),
    );
  }
}
