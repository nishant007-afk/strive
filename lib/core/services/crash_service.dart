import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../constants/app_secrets.dart';

class CrashService {
  static bool _sending = false;

  static Future<void> init() async {
    final originalFlutterError = FlutterError.onError;
    FlutterError.onError = (details) {
      record(details.toString(), details.stack);
      originalFlutterError?.call(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      record(error.toString(), stack);
      return true;
    };
  }

  static void handleUncaught(Object error, StackTrace stack) {
    record(error.toString(), stack);
  }

  static void record(String errorText, StackTrace? stack) {
    final text = _format(errorText, stack);
    unawaited(_persist(text));
    unawaited(_send(text));
  }

  static String _format(String errorText, StackTrace? stack) {
    final now = DateTime.now().toIso8601String();
    var e = errorText;
    if (e.length > 1500) e = e.substring(0, 1500);
    var s = stack?.toString() ?? '';
    if (s.length > 3000) s = s.substring(0, 3000);
    return '[$now] $e\n$s\n\n';
  }

  static Future<void> _persist(String entry) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}crash_log.txt');
      var content = '';
      if (await file.exists()) {
        content = await file.readAsString();
      }
      content += entry;
      if (content.length > 50 * 1024) {
        content = content.substring(content.length ~/ 2);
      }
      await file.writeAsString(content, flush: true);
    } catch (_) {}
  }

  static Future<void> _send(String text) async {
    if (_sending) return;
    _sending = true;
    try {
      await http
          .post(
            Uri.parse('${AppSecrets.dbUrl}/crash'),
            headers: {'x-app-token': AppSecrets.appToken},
            body: {'text': text},
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
    } finally {
      _sending = false;
    }
  }
}
