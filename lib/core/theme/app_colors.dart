import 'package:flutter/material.dart';

/// COLOR DISCIPLINE — usage rules for this palette:
/// - primary         : actions & interaction only (buttons, links, focus, selection, active nav).
/// - success / danger : state feedback only (done / error). Never decorative.
/// - accent           : XP, streaks & highlight moments only.
/// - warning / info   : pending-state and informational feedback only.
/// - Category colors  : habit/category identity only.
/// Never reuse a state/accent color for chrome (surfaces, dividers, icons of convenience).
class AppColors {
  // ────────────────────────────────────────────────────────────────
  // PREMIUM ACCENT PALETTE (vivid, glassmorphism-ready)
  // ────────────────────────────────────────────────────────────────
  // Electric Indigo — primary action & brand
  static const Color electricIndigo = Color(0xFF5B5CFF);
  static const Color electricIndigoLight = Color(0xFF7B7DFF);
  static const Color electricIndigoDark = Color(0xFF4547D9);
  static const Color electricIndigoGlow = Color(0xFF5B5CFF);

  // Vivid Violet — secondary / premium moments
  static const Color vividViolet = Color(0xFF8B5CF6);
  static const Color vividVioletLight = Color(0xFFA78BFA);
  static const Color vividVioletDark = Color(0xFF7C3AED);
  static const Color vividVioletGlow = Color(0xFF8B5CF6);

  // Mint Emerald — success / XP / growth
  static const Color mintEmerald = Color(0xFF10B981);
  static const Color mintEmeraldLight = Color(0xFF34D399);
  static const Color mintEmeraldDark = Color(0xFF059669);
  static const Color mintEmeraldGlow = Color(0xFF10B981);

  // ────────────────────────────────────────────────────────────────
  // SEMANTIC (keep existing names for backward compat)
  // ────────────────────────────────────────────────────────────────
  static const Color primary = electricIndigo;
  static const Color primaryLight = electricIndigoLight;
  static const Color primaryDark = electricIndigoDark;

  static const Color secondary = vividViolet;
  static const Color secondaryLight = vividVioletLight;

  static const Color accent = mintEmerald;
  static const Color accentLight = mintEmeraldLight;

  static const Color success = mintEmerald;
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ────────────────────────────────────────────────────────────────
  // CATEGORY COLORS (unchanged identity)
  // ────────────────────────────────────────────────────────────────
  static const Color health = Color(0xFFEF4444);
  static const Color fitness = Color(0xFFF97316);
  static const Color study = Color(0xFF3B82F6);
  static const Color career = Color(0xFF8B5CF6);
  static const Color money = Color(0xFF22C55E);
  static const Color reading = Color(0xFF06B6D4);
  static const Color meditation = Color(0xFFEC4899);
  static const Color relationships = Color(0xFFF59E0B);
  static const Color social = Color(0xFF14B8A6);
  static const Color discipline = Color(0xFF6366F1);
  static const Color mentalHealth = Color(0xFFA855F7);
  static const Color business = Color(0xFF10B981);

  // ────────────────────────────────────────────────────────────────
  // DEEP SLATE / OBSIDIAN DARK THEME (glassmorphism base)
  // ────────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0B0B0F);      // near-black obsidian
  static const Color darkSurface = Color(0xFF0B0B0F);         // base glass layer
  static const Color darkSurfaceElevated = Color(0xFF121218); // lifted glass
  static const Color darkCard = Color(0xFF14141B);            // card glass (bento block)
  static const Color darkCardElevated = Color(0xFF17171F);    // pressed/hover card (dock)
  static const Color darkBorder = Color(0xFF1E1E2E);          // hairline glass border
  static const Color darkBorderBright = Color(0xFF2A2A3E);    // subtle highlight border
  static const Color darkText = Color(0xFFF8FAFC);            // pure white text
  static const Color darkTextSecondary = Color(0xFF94A3B8);   // slate-400
  static const Color darkTextTertiary = Color(0xFF64748B);    // slate-500

  // ────────────────────────────────────────────────────────────────
  // LIGHT THEME (clean, airy)
  // ────────────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF8FAFC);     // slate-50
  static const Color lightSurface = Color(0xFFFFFFFF);        // pure white
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9); // slate-100
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);         // slate-200
  static const Color lightBorderBright = Color(0xFFCBD5E1);   // slate-300
  static const Color lightText = Color(0xFF0F172A);           // slate-900
  static const Color lightTextSecondary = Color(0xFF475569);  // slate-600
  static const Color lightTextTertiary = Color(0xFF94A3B8);   // slate-400

  // ────────────────────────────────────────────────────────────────
  // AMOLED THEME (true black)
  // ────────────────────────────────────────────────────────────────
  static const Color amoledBackground = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF0A0A0A);
  static const Color amoledCard = Color(0xFF111111);
  static const Color amoledCardElevated = Color(0xFF1A1A1A);
  static const Color amoledBorder = Color(0xFF222222);

  // ────────────────────────────────────────────────────────────────
  // GRADIENT PRESETS (glass-ready, sweeping)
  // ────────────────────────────────────────────────────────────────
  // Main brand sweep: Electric Indigo → Vivid Violet → Mint Emerald
  static const LinearGradient xpGradient = LinearGradient(
    colors: [electricIndigo, vividViolet, mintEmerald],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Sweeping ring gradient for DailyRing (clockwise from top)
  static const SweepGradient ringSweepGradient = SweepGradient(
    colors: [
      electricIndigo,
      vividViolet,
      mintEmerald,
      electricIndigo,
    ],
    startAngle: -1.5708, // -90° (top)
    endAngle: 4.7124,    // 270°
    tileMode: TileMode.clamp,
  );

  // Subtle glass surface gradient
  static const LinearGradient glassSurfaceGradient = LinearGradient(
    colors: [
      Color(0x1AFFFFFF), // 10% white
      Color(0x0FFFFFFF), // 6% white
      Color(0x00FFFFFF), // 0% white
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Dark glass card gradient
  static const LinearGradient darkGlassGradient = LinearGradient(
    colors: [
      Color(0x1AFFFFFF),
      Color(0x0DFFFFFF),
      Color(0x00000000),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light glass card gradient
  static const LinearGradient lightGlassGradient = LinearGradient(
    colors: [
      Color(0xFFFFFFFF),
      Color(0xCCFFFFFF),
      Color(0x80FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Premium button gradient (primary action)
  static const LinearGradient primaryButtonGradient = LinearGradient(
    colors: [electricIndigo, vividViolet],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Premium button gradient (secondary)
  static const LinearGradient secondaryButtonGradient = LinearGradient(
    colors: [vividViolet, mintEmerald],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Danger gradient
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFF97316)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ────────────────────────────────────────────────────────────────
  // SHADOW & GLOW TOKENS
  // ────────────────────────────────────────────────────────────────
  static const double glassBlurRadius = 40.0;
  static const double cardElevation = 0.0; // pure glass, no material elevation

  // Glow colors (used for box-shadows on interactive elements)
  static const Color electricIndigoGlowColor = Color(0x335B5CFF); // 20% opacity
  static const Color vividVioletGlowColor = Color(0x338B5CF6);
  static const Color mintEmeraldGlowColor = Color(0x3310B981);

  // ────────────────────────────────────────────────────────────────
  // HELPERS
  // ────────────────────────────────────────────────────────────────
  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'health': return health;
      case 'fitness': return fitness;
      case 'study': return study;
      case 'career': return career;
      case 'money': return money;
      case 'reading': return reading;
      case 'meditation': return meditation;
      case 'relationships': return relationships;
      case 'social': return social;
      case 'discipline': return discipline;
      case 'mental health': return mentalHealth;
      case 'business': return business;
      default: return primary;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high': return danger;
      case 'medium': return warning;
      case 'low': return success;
      default: return primary;
    }
  }

  /// Returns a glassmorphic container decoration for the current theme
  static BoxDecoration glassDecoration(BuildContext context,
      {bool elevated = false, double borderOpacity = 0.08}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: isDark
          ? (elevated ? darkGlassGradient : LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.04),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ))
          : (elevated ? lightGlassGradient : LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.9),
                Colors.white.withValues(alpha: 0.6),
                Colors.white.withValues(alpha: 0.3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: borderOpacity)
            : Colors.black.withValues(alpha: borderOpacity * 0.5),
        width: 0.5,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.4)
              : Colors.black.withValues(alpha: 0.05),
          blurRadius: glassBlurRadius,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
        // Inner highlight (top-left)
        BoxShadow(
          color: isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.white.withValues(alpha: 0.5),
          blurRadius: 1,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }
}
