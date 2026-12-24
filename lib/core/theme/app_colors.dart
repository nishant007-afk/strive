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
  // INK & SIGNAL PALETTE (warm paper surfaces, flat color, no glow)
  // ────────────────────────────────────────────────────────────────
  // Steel blue — primary action & brand. (Legacy names below keep every
  // existing call site compiling; their values now point at this palette.)
  static const Color electricIndigo = Color(0xFF145C8A);
  static const Color electricIndigoLight = Color(0xFF4A90C2);
  static const Color electricIndigoDark = Color(0xFF0E476B);
  static const Color electricIndigoGlow = Color(0xFF145C8A);

  // Clay — secondary / premium moments
  static const Color vividViolet = Color(0xFFB85C38);
  static const Color vividVioletLight = Color(0xFFD07A52);
  static const Color vividVioletDark = Color(0xFF96452A);
  static const Color vividVioletGlow = Color(0xFFB85C38);

  // Leaf — success / completion
  static const Color mintEmerald = Color(0xFF2E7D4F);
  static const Color mintEmeraldLight = Color(0xFF4C9A68);
  static const Color mintEmeraldDark = Color(0xFF256B42);
  static const Color mintEmeraldGlow = Color(0xFF2E7D4F);

  // Flame — XP, streaks & highlight moments (the "accent" semantic below)
  static const Color flame = Color(0xFFE4572E);
  static const Color flameLight = Color(0xFFF07A52);

  // ────────────────────────────────────────────────────────────────
  // SEMANTIC (keep existing names for backward compat)
  // ────────────────────────────────────────────────────────────────
  static const Color primary = electricIndigo;
  static const Color primaryLight = electricIndigoLight;
  static const Color primaryDark = electricIndigoDark;

  static const Color secondary = vividViolet;
  static const Color secondaryLight = vividVioletLight;

  static const Color accent = flame;
  static const Color accentLight = flameLight;

  static const Color success = mintEmerald;
  static const Color warning = Color(0xFF9C6A12);
  static const Color danger = Color(0xFFB3402E);
  static const Color info = Color(0xFF2F6FBA);

  // ────────────────────────────────────────────────────────────────
  // CATEGORY COLORS (unchanged identity)
  // ────────────────────────────────────────────────────────────────
  static const Color health = Color(0xFFB3402E);
  static const Color fitness = Color(0xFFC25E2E);
  static const Color study = Color(0xFF2F6FBA);
  static const Color career = Color(0xFF6B5B8E);
  static const Color money = Color(0xFF5F7A3A);
  static const Color reading = Color(0xFF177E89);
  static const Color meditation = Color(0xFFB65D7A);
  static const Color relationships = Color(0xFFB7791F);
  static const Color social = Color(0xFF4C956C);
  static const Color discipline = Color(0xFF46627F);
  static const Color mentalHealth = Color(0xFF7A6AA0);
  static const Color business = Color(0xFF2E7D5B);

  // ────────────────────────────────────────────────────────────────
  // DEEP SLATE / OBSIDIAN DARK THEME (glassmorphism base)
  // ────────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF141210); // warm charcoal canvas
  static const Color darkSurface = Color(0xFF1C1A17); // flat surface
  static const Color darkSurfaceElevated = Color(0xFF262320); // lifted surface
  static const Color darkCard = Color(0xFF211E1A); // flat card
  static const Color darkCardElevated = Color(0xFF2B2721); // pressed/hover card
  static const Color darkBorder = Color(0xFF38332B); // hairline border
  static const Color darkBorderBright =
      Color(0xFF4A4438); // subtle highlight border
  static const Color darkText = Color(0xFFF5F0E6); // warm paper white
  static const Color darkTextSecondary = Color(0xFFB9B0A0); // warm taupe
  static const Color darkTextTertiary = Color(0xFF8A8175); // muted warm grey

  // ────────────────────────────────────────────────────────────────
  // LIGHT THEME (clean, airy)
  // ────────────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF6F2EA); // warm paper canvas
  static const Color lightSurface = Color(0xFFFFFFFF); // pure white
  static const Color lightSurfaceElevated = Color(0xFFEFE8DC); // warm sand
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardElevated = Color(0xFFEFE8DC);
  static const Color lightBorder = Color(0xFFE2D9C8); // warm hairline
  static const Color lightBorderBright = Color(0xFFCFC4AE); // sand-300
  static const Color lightText = Color(0xFF1C1917); // warm ink
  static const Color lightTextSecondary = Color(0xFF57534E); // stone-600
  static const Color lightTextTertiary = Color(0xFF857A6B); // muted warm grey

  // ────────────────────────────────────────────────────────────────
  // AMOLED THEME (true black)
  // ────────────────────────────────────────────────────────────────
  static const Color amoledBackground = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF0A0A0A);
  static const Color amoledCard = Color(0xFF111111);
  static const Color amoledCardElevated = Color(0xFF1A1A1A);
  static const Color amoledBorder = Color(0xFF222222);

  // ────────────────────────────────────────────────────────────────
  // GRADIENT PRESETS (kept flat on purpose — solid color per token)
  // ────────────────────────────────────────────────────────────────
  // Main brand color used flat (all stops identical by design)
  static const LinearGradient xpGradient = LinearGradient(
    colors: [electricIndigo, electricIndigo, electricIndigo],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Hero block gradient (DailyFlutterUI-style colour fields, Strive steel).
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF2C81B8), electricIndigo, electricIndigoDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Primary button gradient (steel, top-left to bottom-right).
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2C81B8), electricIndigoDark],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Ring gradient for DailyRing (flat primary, clockwise from top)
  static const SweepGradient ringSweepGradient = SweepGradient(
    colors: [
      electricIndigo,
      electricIndigo,
      electricIndigo,
      electricIndigo,
    ],
    startAngle: -1.5708, // -90° (top)
    endAngle: 4.7124, // 270°
    tileMode: TileMode.clamp,
  );

  // Subtle glass surface gradient
  static const LinearGradient glassSurfaceGradient = LinearGradient(
    colors: [
      Color(0x14FFFFFF),
      Color(0x14FFFFFF),
      Color(0x14FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Dark glass card gradient
  static const LinearGradient darkGlassGradient = LinearGradient(
    colors: [
      Color(0x14FFFFFF),
      Color(0x14FFFFFF),
      Color(0x14FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light glass card gradient
  static const LinearGradient lightGlassGradient = LinearGradient(
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Premium button gradient (primary action)
  static const LinearGradient primaryButtonGradient = LinearGradient(
    colors: [electricIndigo, electricIndigo],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Premium button gradient (secondary)
  static const LinearGradient secondaryButtonGradient = LinearGradient(
    colors: [vividViolet, vividViolet],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Danger gradient (flat brick red)
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFB3402E), Color(0xFFB3402E)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ────────────────────────────────────────────────────────────────
  // SHADOW & GLOW TOKENS
  // ────────────────────────────────────────────────────────────────
  static const double glassBlurRadius = 40.0;
  static const double cardElevation = 0.0; // pure glass, no material elevation

  // Glow colors (used for box-shadows on interactive elements)
  static const Color electricIndigoGlowColor = Color(0x33145C8A); // 20% opacity
  static const Color vividVioletGlowColor = Color(0x33B85C38);
  static const Color mintEmeraldGlowColor = Color(0x332E7D4F);

  // ────────────────────────────────────────────────────────────────
  // HELPERS
  // ────────────────────────────────────────────────────────────────
  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'health':
        return health;
      case 'fitness':
        return fitness;
      case 'study':
        return study;
      case 'career':
        return career;
      case 'money':
        return money;
      case 'reading':
        return reading;
      case 'meditation':
        return meditation;
      case 'relationships':
        return relationships;
      case 'social':
        return social;
      case 'discipline':
        return discipline;
      case 'mental health':
        return mentalHealth;
      case 'business':
        return business;
      default:
        return primary;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return danger;
      case 'medium':
        return warning;
      case 'low':
        return success;
      default:
        return primary;
    }
  }

  /// Returns a glassmorphic container decoration for the current theme
  static BoxDecoration glassDecoration(BuildContext context,
      {bool elevated = false, double borderOpacity = 0.08}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: isDark
          ? (elevated
              ? darkGlassGradient
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ))
          : (elevated
              ? lightGlassGradient
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.85),
                    Colors.white.withValues(alpha: 0.85),
                    Colors.white.withValues(alpha: 0.85),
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
