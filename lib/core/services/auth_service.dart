import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String base = 'https://strive-db.nishantdahal18.workers.dev';
  static const String _settingsBoxName = 'settings';
  static const String _authEmailKey = 'authEmail';
  // Legacy Hive keys (pre-secure-storage). Migrated on first read, then deleted.
  static const String _authTokenKey = 'authToken';
  static const String _authUidKey = 'authUid';

  static const FlutterSecureStorage _secure = FlutterSecureStorage();
  static bool _migrated = false;

  static Future<Box> _settings() async {
    if (Hive.isBoxOpen(_settingsBoxName)) return Hive.box(_settingsBoxName);
    return Hive.openBox(_settingsBoxName);
  }

  /// One-time migration of any legacy Hive-stored token/uid into secure
  /// storage. Deletes the Hive copies afterwards. Safe to call repeatedly.
  static Future<void> _migrateLegacy(Box box) async {
    if (_migrated) return;
    _migrated = true;
    try {
      final legacyToken = box.get(_authTokenKey) as String?;
      final legacyUid = box.get(_authUidKey)?.toString();
      if (legacyToken != null &&
          legacyToken.isNotEmpty &&
          await _secure.read(key: _authTokenKey) == null) {
        await _secure.write(key: _authTokenKey, value: legacyToken);
      }
      if (legacyUid != null &&
          legacyUid.isNotEmpty &&
          await _secure.read(key: _authUidKey) == null) {
        await _secure.write(key: _authUidKey, value: legacyUid);
      }
      if (box.containsKey(_authTokenKey)) {
        await box.delete(_authTokenKey);
      }
      if (box.containsKey(_authUidKey)) {
        await box.delete(_authUidKey);
      }
    } catch (_) {}
  }

  /// Reads the session token from secure storage (migrating legacy Hive
  /// storage on first read). Returns null when signed out / unavailable.
  static Future<String?> readToken() async {
    try {
      await _migrateLegacy(await _settings());
      return await _secure.read(key: _authTokenKey);
    } catch (_) {
      return null;
    }
  }

  /// Reads the session uid from secure storage (see [readToken]).
  static Future<String?> readUid() async {
    try {
      await _migrateLegacy(await _settings());
      return await _secure.read(key: _authUidKey);
    } catch (_) {
      return null;
    }
  }

  /// Deletes token/uid from secure storage (used by sign-out and data wipe).
  static Future<void> clearSecureSession() async {
    try {
      await _secure.delete(key: _authTokenKey);
      await _secure.delete(key: _authUidKey);
    } catch (_) {}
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
      await _secure.write(key: _authTokenKey, value: token);
    }
    if (uid != null) {
      await _secure.write(key: _authUidKey, value: uid.toString());
    }
    await box.put(_authEmailKey, email.toLowerCase().trim());
    // Never leave a legacy plaintext copy behind in Hive.
    if (box.containsKey(_authTokenKey)) await box.delete(_authTokenKey);
    if (box.containsKey(_authUidKey)) await box.delete(_authUidKey);
  }

  /// error codes: 'exists', 'verification_required', 'network', 'server'.
  /// New accounts are not signed in until the emailed code is verified.
  static Future<String?> signUp(String email, String password) async {
    final (status, res) = await _postDetailed(
        '/auth/signup', {'email': email.trim(), 'password': password});
    if (status == -1) return 'network';
    if (status != 200) return status == 409 ? 'exists' : 'server';
    if (res?['verification_required'] == true) return 'verification_required';
    if (res != null) await _persistSession(res, email);
    return null;
  }

  /// error codes: 'invalid', 'verification_required', 'network', 'server'
  static Future<String?> signIn(String email, String password) async {
    final (status, res) = await _postDetailed(
        '/auth/login', {'email': email.trim(), 'password': password});
    if (status == -1) return 'network';
    if (status == 403) return 'verification_required';
    if (status != 200) return status == 401 ? 'invalid' : 'server';
    if (res != null) await _persistSession(res, email);
    return null;
  }

  /// Exchanges the emailed verification code for a session.
  /// error codes: 'invalid_code', 'network', 'server'
  static Future<String?> verifyEmail(String email, String code) async {
    final (status, res) = await _postDetailed('/auth/verify', {
      'email': email.trim().toLowerCase(),
      'code': code.replaceAll(RegExp(r'[\s-]'), ''),
    });
    if (status == -1) return 'network';
    if (status == 401) return 'invalid_code';
    if (status != 200) return 'server';
    if (res != null) await _persistSession(res, email);
    return null;
  }

  /// Asks the server to email a fresh verification code (generic response).
  /// error codes: 'network', 'server'
  static Future<String?> requestVerification(String email) async {
    final (status, _) = await _postDetailed(
        '/auth/verify/request', {'email': email.trim().toLowerCase()});
    if (status == -1) return 'network';
    if (status != 200) return 'server';
    return null;
  }

  /// Requests a password-reset code for [email]. Returns (errorCode,
  /// resetToken); the token is non-null only when the worker echoes it
  /// (dev affordance) - in production it is delivered out-of-band and
  /// entered by the user. The endpoint never reveals whether an account
  /// exists for the email.
  static Future<(String?, String?)> requestPasswordReset(String email) async {
    final (status, res) = await _postDetailed(
        '/auth/forgot', {'email': email.trim().toLowerCase()});
    if (status == -1) return ('network', null);
    if (status != 200) return ('server', null);
    final token = res?['reset_token'];
    return (null, token is String && token.isNotEmpty ? token : null);
  }

  /// Exchanges a reset [token] for [newPassword].
  /// error codes: 'invalid_token', 'invalid', 'network', 'server'
  static Future<String?> resetPassword(String token, String newPassword) async {
    final (status, _) = await _postDetailed('/auth/reset', {
      'token': token.trim(),
      'newPassword': newPassword,
    });
    if (status == -1) return 'network';
    if (status == 200) return null;
    if (status == 401) return 'invalid_token';
    if (status == 400) return 'invalid';
    return 'server';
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

  /// Forgets the remembered account on this device so the next launch opens
  /// the auth screen instead of resuming the session. The live session and
  /// the server are left untouched.
  static Future<void> forgetRememberedAccount() async {
    final box = await _settings();
    await box.delete(_authEmailKey);
  }

  static Future<void> signOut() async {
    await clearSecureSession();
    final box = await _settings();
    await box.delete(_authEmailKey);
    await box.delete(_authTokenKey);
    await box.delete(_authUidKey);
  }
}
