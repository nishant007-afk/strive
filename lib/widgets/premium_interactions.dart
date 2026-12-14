import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Premium haptic feedback utilities for tactile micro-interactions.
class Haptics {
  /// Light impact for subtle feedback (chip selection, small taps).
  static void light() => HapticFeedback.lightImpact();

  /// Medium impact for important actions (completion, navigation).
  static void medium() => HapticFeedback.mediumImpact();

  /// Heavy impact for significant milestones (level up, achievement unlock).
  static void heavy() => HapticFeedback.heavyImpact();

  /// Selection click for toggle-like interactions.
  static void selection() => HapticFeedback.selectionClick();

  /// Success pattern: medium then light (completion celebrations).
  static void success() {
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.lightImpact();
    });
  }

  /// Warning pattern: double light tap (errors, warnings).
  static void warning() {
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 80), () {
      HapticFeedback.lightImpact();
    });
  }
}

/// Spring physics constants for smooth animations.
class SpringPhysics {
  // Gentle bounce for cards and containers
  static const SpringDescription gentle = SpringDescription(
    mass: 1.0,
    stiffness: 300.0,
    damping: 30.0,
  );

  // Bouncy for playful elements (badges, buttons)
  static const SpringDescription bouncy = SpringDescription(
    mass: 1.0,
    stiffness: 400.0,
    damping: 18.0,
  );

  // Snappy for quick interactions (taps, selections)
  static const SpringDescription snappy = SpringDescription(
    mass: 1.0,
    stiffness: 600.0,
    damping: 22.0,
  );

  // Elastic for dramatic reveals (level up, celebration)
  static const SpringDescription elastic = SpringDescription(
    mass: 1.0,
    stiffness: 200.0,
    damping: 12.0,
  );
}
