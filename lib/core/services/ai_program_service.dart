import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/app_secrets.dart';

class AiProgramResult {
  final bool ok;
  final bool rejected;
  final List<Map<String, dynamic>> programs;
  const AiProgramResult({
    required this.ok,
    this.rejected = false,
    this.programs = const [],
  });
}

/// Calls the backend AI planner to turn a free-text skill request into a
/// mission roadmap. ok=true carries normalized program maps
/// ({title, area, difficulty, days, missions:[{title, xp}]}); rejected=true
/// means the server refused the topic; anything else is treated as network
/// failure so the caller can offer a retry.
class AiProgramService {
  static Future<AiProgramResult> generate({
    required String token,
    required List<Map<String, String>> requests,
    required Map<String, dynamic> profile,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('${AppSecrets.dbUrl}/ai/program'),
            headers: {
              'Content-Type': 'application/json',
              'x-app-token': AppSecrets.appToken,
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'requests': requests, 'profile': profile}),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map) {
          if (decoded['rejected'] == true) {
            return const AiProgramResult(ok: false, rejected: true);
          }
          final raw = decoded['programs'];
          if (raw is List) {
            final programs = <Map<String, dynamic>>[];
            var n = 0;
            for (final e in raw) {
              if (e is! Map) continue;
              final m = Map<String, dynamic>.from(e);
              final missions = <Map<String, dynamic>>[];
              final rawMissions = (m['missions'] as List?) ?? const [];
              for (final mi in rawMissions) {
                if (mi is! Map) continue;
                missions.add({
                  'title': (mi['title'] ?? '').toString(),
                  'xp': ((mi['xp'] as num?) ?? 20).toInt(),
                  'difficulty': (mi['difficulty'] ?? 'Medium').toString(),
                });
              }
              if (missions.isEmpty) {
                missions.add({
                  'title': 'First session: 20 focused minutes',
                  'xp': 20,
                  'difficulty': 'Easy',
                });
              }
              programs.add({
                'id': 'ai_${DateTime.now().millisecondsSinceEpoch}_${n++}',
                'title': (m['title'] ?? '').toString().trim().isEmpty
                    ? 'Custom Program'
                    : m['title'].toString(),
                'area': (m['area'] ?? 'Personal Growth').toString(),
                'attr': (m['attr'] ?? 'growth').toString(),
                'difficulty': (m['difficulty'] ?? 'Medium').toString(),
                'days': ((m['days'] as num?) ?? missions.length).toInt(),
                'why': (m['why'] ?? '').toString(),
                'missions': missions,
              });
            }
            if (programs.isNotEmpty) {
              return AiProgramResult(ok: true, programs: programs);
            }
          }
        }
        return const AiProgramResult(ok: false);
      }
      if (res.statusCode == 403 || res.statusCode == 422) {
        return const AiProgramResult(ok: false, rejected: true);
      }
      return const AiProgramResult(ok: false);
    } catch (_) {
      return const AiProgramResult(ok: false);
    }
  }
}
