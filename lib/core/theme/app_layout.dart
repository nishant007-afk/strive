import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme_colors.dart';

/// Unified layout system used across every screen.
/// Replaces cards with consistent margins, spacing, dividers and section titles.
class AppLayout {
  // Page margins, the single source of truth for horizontal/vertical page inset.
  static const double pageHorizontal = 20.0;
  static const double pageVertical = 16.0;

  /// Standard padding for a screen's scrollable body (same on every page).
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
    vertical: pageVertical,
  );

  // Spacing scale (consistent gaps between elements everywhere).
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  /// Vertical gap between two major sections on a page.
  static const double sectionGap = xl;

  /// Vertical gap between sibling items inside a section.
  static const double itemGap = md;

  const AppLayout._();
}

/// Small, muted, uppercase heading that introduces a group of content.
/// Renders with the standard page horizontal margin so titles align with content.
class SectionTitle extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry padding;
  final Widget? trailing;

  const SectionTitle(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.only(bottom: AppLayout.sm),
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppThemeColors.textTertiary(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Flat premium surface: solid card color, 1px hairline border, no blur,
/// no glow, no shadow. Use for every card-like container in features.
class AppSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final bool showShadow;

  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.color,
    this.onTap,
    this.showShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppThemeColors.border(context), width: 1),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                      alpha: AppThemeColors.isDark(context) ? 0.25 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: child,
    );
    if (onTap == null) {
      return margin == null ? surface : Container(margin: margin, child: surface);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: GestureDetector(onTap: onTap, child: surface),
      ),
    );
  }
}

/// Thin separator used between list rows / content blocks.
/// Inset by the page margin so it aligns with content (not the screen edge).
class AppDivider extends StatelessWidget {
  final bool inset;
  final double? height;

  const AppDivider({super.key, this.inset = false, this.height});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: inset
          ? const EdgeInsets.symmetric(horizontal: AppLayout.pageHorizontal)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(
            height: height ?? 1,
            thickness: 0.5,
            color: AppThemeColors.border(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

