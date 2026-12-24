import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../widgets/animated_overlay.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/tasks/tasks_screen.dart';
import '../../features/habits/habits_screen.dart';
import '../../features/ai_coach/ai_coach_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/focus/focus_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/notifications/notifications_screen.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String habits = '/habits';
  static const String coach = '/coach';
  static const String analytics = '/analytics';
  static const String calendar = '/calendar';
  static const String focus = '/focus';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';

  static BuildContext? get currentContext => navigatorKey.currentContext;
  static NavigatorState? get navigator => navigatorKey.currentState;

  static final Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnboardingScreen(),
    home: (_) => const HomeScreen(),
    tasks: (_) => const TasksScreen(),
    habits: (_) => const HabitsScreen(),
    coach: (_) => const AiCoachScreen(),
    analytics: (_) => const AnalyticsScreen(),
    calendar: (_) => const CalendarScreen(),
    focus: (_) => const FocusScreen(),
    profile: (_) => const ProfileScreen(),
    settings: (_) => const SettingsScreen(),
    notifications: (_) => const NotificationsScreen(),
  };

  static Future<void> push(String routeName, {Object? arguments}) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.pushNamed(routeName, arguments: arguments);
  }

  static Future<void> pushReplacement(String routeName,
      {Object? arguments}) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.pushReplacementNamed(routeName, arguments: arguments);
  }

  static Future<void> pushAndRemoveAll(Widget page) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => page),
      (_) => false,
    );
  }

  static void pop() {
    navigator?.pop();
  }

  static void popUntilRoot() {
    navigator?.popUntil((route) => route.isFirst);
  }

  static bool canPop() => navigator?.canPop() ?? false;

  static Future<void> pushFade(Widget page) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity:
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  static Future<void> pushSlideUp(Widget page) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  static Future<void> pushSlideRight(Widget page) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  static Future<void> pushScale(Widget page) async {
    final nav = navigator;
    if (nav == null) return;
    await nav.push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return ScaleTransition(
            scale:
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // Animated overlay notifications instead of SnackBars
  static void showSnackBar(String message, {Color? color, Duration? duration}) {
    final context = currentContext;
    if (context == null) return;
    AnimatedOverlay.show(
      context: context,
      message: message,
      icon: Icons.info_outline_rounded,
      color: color ?? AppColors.primary,
      duration: duration ?? const Duration(seconds: 2),
    );
  }
}
