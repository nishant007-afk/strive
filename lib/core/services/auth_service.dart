import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String base = 'https://strive-db.nishantdahal18.workers.dev';
  static const String _settingsBoxName = 'settings';
  static const String _authEmailKey = 'authEmail';
  static const String _authTokenKey = 'authToken';
  static const String _authUidKey = 'authUid';

  static Future<Box> _settings() async {
    if (Hive.isBoxOpen(_settingsBoxName)) return Hive.box(_settingsBoxName);
    return Hive.openBox(_settingsBoxName);
  }

  static Future<Map<String, dynamic>?> _post(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(
            Uri.parse('$base$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns (statusCode, parsedBody). statusCode -1 means network failure.
  static Future<(int, Map<String, dynamic>?)> _postDetailed(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(
            Uri.parse('$base$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      Map<String, dynamic>? decoded;
      try {
        final d = jsonDecode(res.body);
        if (d is Map) decoded = Map<String, dynamic>.from(d);
      } catch (_) {}
      return (res.statusCode, decoded);
    } catch (_) {
      return (-1, null);
    }
  }

  static Future<void> _persistSession(
      Map<String, dynamic> res, String email) async {
    final box = await _settings();
    final token = res['token'];
    final uid = res['uid'];
    if (token is String && token.isNotEmpty) {
      await box.put(_authTokenKey, token);
    }
    if (uid != null) {
      await box.put(_authUidKey, uid.toString());
    }
    await box.put(_authEmailKey, email.toLowerCase().trim());
  }

  /// error codes: 'exists', 'network', 'server'
  static Future<String?> signUp(String email, String password) async {
    final (status, res) =
        await _postDetailed('/auth/signup', {'email': email.trim(), 'password': password});
    if (status == -1) return 'network';
    if (status != 200) return status == 409 ? 'exists' : 'server';
    if (res != null) await _persistSession(res, email);
    return null;
  }

  /// error codes: 'invalid', 'network', 'server'
  static Future<String?> signIn(String email, String password) async {
    final (status, res) =
        await _postDetailed('/auth/login', {'email': email.trim(), 'password': password});
    if (status == -1) return 'network';
    if (status != 200) return status == 401 ? 'invalid' : 'server';
    if (res != null) await _persistSession(res, email);
    return null;
  }

  static String? currentEmail() {
    if (!Hive.isBoxOpen(_settingsBoxName)) return null;
    final value = Hive.box(_settingsBoxName).get(_authEmailKey);
    return value is String && value.isNotEmpty ? value : null;
  }

  static Future<void> setCurrent(String email) async {
    final box = await _settings();
    await box.put(_authEmailKey, email.toLowerCase().trim());
  }

  static Future<void> signOut() async {
    final box = await _settings();
    await box.delete(_authTokenKey);
    await box.delete(_authUidKey);
    await box.delete(_authEmailKey);
  }
}
