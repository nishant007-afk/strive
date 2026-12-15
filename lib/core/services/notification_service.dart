import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int weeklyReviewId = 3000001;
  static const int dailyRecapId = 3000002;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static int _kindId(String seed, int offset) =>
      offset + ((seed.hashCode & 0x7fffffff) % 1000000);

  static int habitReminderId(String habitId, String time) =>
      _kindId('habit:$habitId:$time', 1000000);

  static int examReminderId(String name, String dateIso, int daysBefore) =>
      _kindId('exam:$name:$dateIso:$daysBefore', 2000000);

  Future<void> init() async {
    if (_initialized) return;
    const androidInit =
        AndroidInitializationSettings('@mipmap/launcher');
    const settings = InitializationSettings(android: androidInit);
    try {
      await _plugin.initialize(settings);
    } catch (_) {}
    tzdata.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kathmandu'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> cancelAllApp() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          'strive_general',
          'Strive',
          channelDescription: 'General Strive notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  tz.TZDateTime _next(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> _zoned(
      int id, String title, String body, tz.TZDateTime when,
      {DateTimeComponents? match}) async {
    for (final mode in [
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexact,
    ]) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          _details,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: mode,
          matchDateTimeComponents: match,
        );
        return;
      } catch (_) {}
    }
  }

  Future<void> scheduleDaily(
      int id, String title, String body, int hour, int minute) async {
    if (!_initialized) return;
    await _zoned(id, title, body, _next(hour, minute),
        match: DateTimeComponents.time);
  }

  Future<void> scheduleOneShot(
      int id, String title, String body, DateTime when) async {
    if (!_initialized) return;
    final scheduled = tz.TZDateTime.from(when, tz.local);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.local))) return;
    for (final mode in [
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexact,
    ]) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          scheduled,
          _details,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: mode,
        );
        return;
      } catch (_) {}
    }
  }

  Future<void> scheduleWeekly(
      int id, String title, String body, int weekday, int hour, int minute) async {
    if (!_initialized) return;
    var scheduled = _next(hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _zoned(id, title, body, scheduled,
        match: DateTimeComponents.dayOfWeekAndTime);
  }
}
