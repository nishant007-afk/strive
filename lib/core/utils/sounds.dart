import 'package:flutter/services.dart';

class AppSounds {
  // Haptic feedback patterns
  static void taskComplete() {
    HapticFeedback.mediumImpact();
  }

  static void habitToggle() {
    HapticFeedback.lightImpact();
  }

  static void levelUp() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.heavyImpact();
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.heavyImpact();
    });
  }

  static void achievement() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 150), () {
      HapticFeedback.heavyImpact();
    });
  }

  static void error() {
    HapticFeedback.vibrate();
  }

  static void buttonTap() {
    HapticFeedback.selectionClick();
  }

  static void swipeAction() {
    HapticFeedback.lightImpact();
  }

  static void deleteAction() {
    HapticFeedback.mediumImpact();
  }

  static void xpGain() {
    HapticFeedback.lightImpact();
  }

  static void streakMilestone() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.heavyImpact();
    });
  }

  static void focusSessionComplete() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 300), () {
      HapticFeedback.mediumImpact();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      HapticFeedback.heavyImpact();
    });
  }
}
