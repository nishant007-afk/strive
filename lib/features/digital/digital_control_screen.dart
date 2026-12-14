import 'dart:convert';

import 'package:app_usage/app_usage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_secrets.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/utils/text_clean.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/animated_overlay.dart';

class DigitalControlScreen extends StatefulWidget {
  const DigitalControlScreen({super.key});

  @override
  State<DigitalControlScreen> createState() => _DigitalControlScreenState();
}

class _DigitalControlScreenState extends State<DigitalControlScreen>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('strive/system');
  static const List<String> _socialKeywords = [
    'instagram',
    'facebook',
    'snapchat',
    'tiktok',
    'twitter',
    'reddit',
    'threads',
    'messenger',
    'whatsapp',
    'telegram',
    'discord',
  ];
  static const List<String> _gamingNames = [
    'freefire',
    'pubg',
    'mobilelegends',
    'roblox',
    'minecraft',
    'clash',
    'brawl',
    'cod',
  ];

  bool _hasAccess = false;
  bool _checking = true;
  bool _planBusy = false;
  int _social = 0;
  int _gaming = 0;
  int _youtube = 0;
  int _focus = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final log = context.read<AppState>().rpg.digitalLog(DateTime.now());
      setState(() {
        _social = (log?['social'] as num?)?.toInt() ?? 0;
        _gaming = (log?['gaming'] as num?)?.toInt() ?? 0;
        _youtube = (log?['youtube'] as num?)?.toInt() ?? 0;
        _focus = (log?['focus'] as num?)?.toInt() ?? 0;
      });
    });
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _check();
    }
  }

  Future<void> _check() async {
    bool granted = false;
    try {
      granted = await _channel.invokeMethod('hasUsageAccess') == true;
    } catch (_) {
      granted = false;
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = granted;
      _checking = false;
    });
  }

  Future<void> _openUsageSettings() async {
    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } catch (_) {}
  }

  Future<void> _sync() async {
    final rpg = context.read<AppState>().rpg;
    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(hours: 24));
      final usage = await AppUsage().getAppUsage(start, end);
      var socialMinutes = 0;
      var gamingMinutes = 0;
      var youtubeMinutes = 0;
      for (final info in usage) {
        final minutes = info.usage.inMinutes;
        if (minutes <= 0) continue;
        final name = info.appName.trim().toLowerCase();
        final pkg = info.packageName.toLowerCase();
        final key = '$name $pkg';
        final compact = name.replaceAll(' ', '');
        if (_socialKeywords.any(key.contains)) {
          socialMinutes += minutes;
        } else if (key.contains('youtube')) {
          youtubeMinutes += minutes;
        } else if (key.contains('game') ||
            _gamingNames.any(compact.contains)) {
          gamingMinutes += minutes;
        }
      }
      final now = DateTime.now();
      final existing = rpg.digitalLog(now) ?? <String, dynamic>{};
      final merged = Map<String, dynamic>.from(existing);
      merged['social'] = socialMinutes;
      merged['gaming'] = gamingMinutes;
      merged['youtube'] = youtubeMinutes;
      merged['focus'] = (existing['focus'] as num?)?.toInt() ?? 0;
      merged['auto'] = true;
      merged['total'] = socialMinutes + gamingMinutes + youtubeMinutes;
      rpg.setDigitalLog(now, merged);
      if (!mounted) return;
      setState(() {
        _social = socialMinutes;
        _gaming = gamingMinutes;
        _youtube = youtubeMinutes;
        _focus = (merged['focus'] as num?)?.toInt() ?? 0;
      });
      AnimatedOverlay.showSuccess(context, 'Screen time synced');
    } catch (_) {
      if (!mounted) return;
      AnimatedOverlay.showError(context, 'Sync failed');
    }
  }

  Widget _head(String index, String title) => Padding(
        padding: const EdgeInsets.only(bottom: AppLayout.md),
        child: Row(
          children: [
            Text(index,
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title.toUpperCase(),
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: AppThemeColors.textTertiary(context))),
            ),
          ],
        ),
      );

  Widget _hairline() => Divider(
      height: 1,
      thickness: 0.5,
      color: AppThemeColors.border(context).withValues(alpha: 0.6));

  Color _blockColor(BuildContext context) =>
      AppThemeColors.isDark(context)
          ? const Color(0xFF14141B)
          : AppThemeColors.card(context);

  Widget _screenTimeSection() {
    if (_checking) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text('Checking access...',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context))),
        ],
      );
    }
    if (!_hasAccess) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share app usage',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: 4),
          Text(
              'Used to track your screen time automatically. Stays on this device.',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  height: 1.45,
                  color: AppThemeColors.textSecondary(context))),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _openUsageSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
              ),
              child: Text('Allow access',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            size: 20, color: AppColors.success),
        const SizedBox(width: 10),
        Expanded(
          child: Text('Screen time connected',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.text(context))),
        ),
        TextButton(
          onPressed: _sync,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          ),
          child: Text('Sync today',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary)),
        ),
      ],
    );
  }

  void _step(int which, int delta) {
    setState(() {
      switch (which) {
        case 0:
          _social = (_social + delta).clamp(0, 1440);
          break;
        case 1:
          _gaming = (_gaming + delta).clamp(0, 1440);
          break;
        case 2:
          _youtube = (_youtube + delta).clamp(0, 1440);
          break;
        default:
          _focus = (_focus + delta).clamp(0, 1440);
      }
    });
  }

  Future<void> _save() async {
    final rpg = context.read<AppState>().rpg;
    rpg.setDigitalLog(DateTime.now(), {
      'social': _social,
      'gaming': _gaming,
      'youtube': _youtube,
      'focus': _focus,
      'auto': false,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppThemeColors.cardElevated(context),
        content: Text('Today saved',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppThemeColors.text(context))),
      ),
    );
    setState(() {});
  }

  Widget _logRow(String label, int value, int step, int which) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context))),
          ),
          SizedBox(
            width: 72,
            child: Text('$value min',
                textAlign: TextAlign.end,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppThemeColors.text(context))),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              tooltip: 'Subtract $step min',
              onPressed: () => _step(which, -step),
              icon: const Icon(Icons.remove_rounded, size: 20),
              color: AppThemeColors.textSecondary(context),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              tooltip: 'Add $step min',
              onPressed: () => _step(which, step),
              icon: const Icon(Icons.add_rounded, size: 20),
              color: AppColors.primary,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _patternsSection(List<Map<String, dynamic>> week) {
    final logged =
        week.where((e) => e['log'] != null).toList();
    if (logged.length < 3) {
      return Text('Log 3 days to unlock patterns.',
          softWrap: true,
          style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.45,
              color: AppThemeColors.textSecondary(context)));
    }
    var socialSum = 0;
    var focusSum = 0;
    var maxTotal = 0;
    String maxDayName = '';
    for (final e in logged) {
      final log = e['log'] as Map<String, dynamic>;
      final s = (log['social'] as num?)?.toInt() ?? 0;
      final g = (log['gaming'] as num?)?.toInt() ?? 0;
      final y = (log['youtube'] as num?)?.toInt() ?? 0;
      final f = (log['focus'] as num?)?.toInt() ?? 0;
      socialSum += s + g + y;
      focusSum += f;
      final total = s + g + y + f;
      if (total > maxTotal) {
        maxTotal = total;
        maxDayName = _dayName(e['day'] as DateTime);
      }
    }
    final avgSocial = (socialSum / logged.length).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _patternLine(
            'Social media averages $avgSocial min per logged day across ${logged.length} days.'),
        _patternLine('Focus time totals $focusSum min this week.'),
        if (maxTotal > 0)
          _patternLine('Heaviest day was $maxDayName at $maxTotal min.'),
      ],
    );
  }

  Widget _patternLine(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 7),
            decoration:
                const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.45,
                    color: AppThemeColors.textSecondary(context))),
          ),
        ],
      ),
    );
  }

  String _dayName(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      default:
        return 'Sun';
    }
  }

  List<Map<String, dynamic>> _weekLogs() {
    final rpg = context.read<AppState>().rpg;
    final now = DateTime.now();
    return List.generate(7, (i) {
      final d = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      return {'day': d, 'log': rpg.digitalLog(d)};
    });
  }

  String _plain(String s) => plainText(s);

  String _planDayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Real daily logs for the last 7 days, keyed by date.
  Map<String, dynamic> _last7Logs() {
    final rpg = context.read<AppState>().rpg;
    final now = DateTime.now();
    final out = <String, dynamic>{};
    for (var i = 6; i >= 0; i--) {
      final d =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final log = rpg.digitalLog(d);
      if (log == null) continue;
      out[_planDayKey(d)] = {
        'social': (log['social'] as num?)?.toInt() ?? 0,
        'gaming': (log['gaming'] as num?)?.toInt() ?? 0,
        'youtube': (log['youtube'] as num?)?.toInt() ?? 0,
        'focus': (log['focus'] as num?)?.toInt() ?? 0,
      };
    }
    return out;
  }

  /// Live per-category averages over logged days of the last week.
  Map<String, int> _actualAvg() {
    final logs = _last7Logs();
    if (logs.isEmpty) return {'social': 0, 'gaming': 0, 'youtube': 0};
    var s = 0;
    var g = 0;
    var y = 0;
    for (final l in logs.values) {
      s += l['social'] as int;
      g += l['gaming'] as int;
      y += l['youtube'] as int;
    }
    return {
      'social': (s / logs.length).round(),
      'gaming': (g / logs.length).round(),
      'youtube': (y / logs.length).round(),
    };
  }

  Future<void> _generatePlan() async {
    if (_planBusy) return;
    setState(() => _planBusy = true);
    try {
      final rpg = context.read<AppState>().rpg;
      final week = _last7Logs();
      final avg = _actualAvg();
      final areas = rpg.focusAreas.join(', ');
      final goals = rpg.goals.join(', ');
      final now = DateTime.now();
      final instruction =
          'Today is ${DateFormat('MMMM d, yyyy').format(now)}. '
          'You plan screen time cuts for a student. Their real logged minutes '
          'for the last 7 days, one entry per logged day: ${jsonEncode(week)}. '
          'Daily averages: social ${avg['social']}m, gaming ${avg['gaming']}m, '
          'youtube ${avg['youtube']}m. Focus areas: '
          '${areas.isEmpty ? 'none listed' : areas}. Goals: '
          '${goals.isEmpty ? 'none listed' : goals}. '
          'Build a plan for THIS WEEK. Each target is a realistic DAILY minute '
          'cap. Cut about 20 to 30 percent from their worst category and keep '
          'focus time encouraged. Reply with STRICT minified JSON only, no '
          'markdown, no extra text: {"targets":{"social":<daily minutes int>,'
          '"gaming":<daily minutes int>,"youtube":<daily minutes int>},'
          '"steps":[exactly 4 short actions, each max 9 words],'
          '"note":"one sentence"}. Plain text only, never asterisks or hashes.';
      final res = await http
          .post(
            Uri.parse(AppSecrets.aiUrl),
            headers: {
              'x-app-token': AppSecrets.appToken,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': AppSecrets.aiModel,
              'messages': [
                {'role': 'user', 'content': instruction},
              ],
              'max_tokens': 300,
            }),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final body = jsonDecode(res.body);
      final text = body['choices']?[0]?['message']?['content'];
      if (text is! String) throw Exception('bad shape');
      var t = text.trim();
      if (t.contains('```')) {
        t = t.replaceAll('```json', '').replaceAll('```', '').trim();
      }
      final sIdx = t.indexOf('{');
      final eIdx = t.lastIndexOf('}');
      if (sIdx < 0 || eIdx <= sIdx) throw Exception('no json');
      final parsed = jsonDecode(t.substring(sIdx, eIdx + 1));
      if (parsed is! Map) throw Exception('not a map');
      final rawTargets = parsed['targets'];
      if (rawTargets is! Map) throw Exception('no targets');
      int tgt(String k) => ((rawTargets[k] as num?) ?? -1).toInt();
      final socialT = tgt('social');
      final gamingT = tgt('gaming');
      final youtubeT = tgt('youtube');
      if (socialT < 0 || gamingT < 0 || youtubeT < 0) {
        throw Exception('bad targets');
      }
      final rawSteps = parsed['steps'];
      if (rawSteps is! List) throw Exception('no steps');
      final steps = rawSteps
          .map((e) => _plain(e.toString()))
          .where((e) => e.isNotEmpty)
          .take(4)
          .toList();
      if (steps.length < 4) throw Exception('short steps');
      final note = _plain((parsed['note'] ?? '').toString());
      if (note.isEmpty) throw Exception('no note');
      await rpg.setDigitalPlan({
        'createdAt': DateTime.now().toIso8601String(),
        'targets': {
          'social': socialT.clamp(0, 1440),
          'gaming': gamingT.clamp(0, 1440),
          'youtube': youtubeT.clamp(0, 1440),
        },
        'steps': steps,
        'note': note,
        'doneSteps': <int>[],
      });
      if (!mounted) return;
      setState(() => _planBusy = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _planBusy = false);
      AnimatedOverlay.showError(context, 'Could not build a plan. Try again.');
    }
  }

  void _showAccessToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppThemeColors.cardElevated(context),
        content: Text('Grant screen time access first.',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppThemeColors.text(context))),
      ),
    );
  }

  void _togglePlanStep(int i) {
    final rpg = context.read<AppState>().rpg;
    final plan = Map<String, dynamic>.from(rpg.digitalPlan);
    final done = List<int>.from(
        ((plan['doneSteps'] as List?) ?? const <dynamic>[])
            .map((e) => (e as num).toInt()));
    done.contains(i) ? done.remove(i) : done.add(i);
    plan['doneSteps'] = done;
    rpg.setDigitalPlan(plan);
    setState(() {});
  }

  Future<void> _clearPlan() async {
    await context.read<AppState>().rpg.setDigitalPlan(<String, dynamic>{});
    if (!mounted) return;
    setState(() {});
  }

  Widget _buildPlanSection(AppState app) {
    final plan = app.rpg.digitalPlan;
    if (plan.isEmpty && !_hasAccess) {
      return Opacity(
        opacity: 0.45,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showAccessToast,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Build my screen time plan',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context))),
              const SizedBox(height: 4),
              Text('Based on your real usage from this week.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.45,
                      color: AppThemeColors.textSecondary(context))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Text('Create plan',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (plan.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Build my screen time plan',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: 4),
          Text('Based on your real usage from this week.',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  height: 1.45,
                  color: AppThemeColors.textSecondary(context))),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _planBusy ? null : _generatePlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
              ),
              child: _planBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text('Create plan',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    }
    final avg = _actualAvg();
    final targets = Map<String, dynamic>.from((plan['targets'] as Map?) ?? {});
    int tgt(String k) => ((targets[k] as num?) ?? 0).toInt();
    final steps = ((plan['steps'] as List?) ?? const <dynamic>[])
        .map((e) => _plain(e.toString()))
        .where((e) => e.isNotEmpty)
        .toList();
    final note = _plain((plan['note'] ?? '').toString());
    final done = ((plan['doneSteps'] as List?) ?? const <dynamic>[])
        .map((e) => (e as num).toInt())
        .toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(note,
            softWrap: true,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppThemeColors.text(context))),
        const SizedBox(height: AppLayout.sm),
        _planCategoryRow('Social', avg['social']!, tgt('social')),
        _hairline(),
        _planCategoryRow('Gaming', avg['gaming']!, tgt('gaming')),
        _hairline(),
        _planCategoryRow('YouTube', avg['youtube']!, tgt('youtube')),
        const SizedBox(height: AppLayout.lg),
        Padding(
          padding: const EdgeInsets.only(bottom: AppLayout.md),
          child: Text('THIS WEEK',
              softWrap: true,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: AppThemeColors.textTertiary(context))),
        ),
        for (var i = 0; i < steps.length; i++)
          _planStepRow(i, steps[i], done.contains(i)),
        Row(
          children: [
            TextButton(
              onPressed: !_hasAccess
                  ? _showAccessToast
                  : (_planBusy ? null : _generatePlan),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text('New plan',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: !_hasAccess
                          ? AppThemeColors.textTertiary(context)
                          : AppColors.primary)),
            ),
            const Spacer(),
            TextButton(
              onPressed: _planBusy ? null : _clearPlan,
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text('Clear',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _planCategoryRow(String label, int actualAvg, int target) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context))),
              Text(_plain('$actualAvg m avg'),
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppThemeColors.textSecondary(context))),
            ],
          ),
          const SizedBox(height: 6),
          _planBar(actualAvg, target),
          const SizedBox(height: 4),
          Text(_plain('Target $target m/day'),
              style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }

  /// Dual-layer bar: actual fill on a track, with a thin marker line at the
  /// target position on the same scale (target = full track when under cap).
  Widget _planBar(int actualAvg, int target) {
    var scale = actualAvg > target ? actualAvg : target;
    if (scale < 1) scale = 1;
    final fillFrac = (actualAvg / scale).clamp(0.0, 1.0);
    final markFrac = (target / scale).clamp(0.0, 1.0);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return SizedBox(
        height: 12,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              width: double.infinity,
              height: 5,
              decoration: BoxDecoration(
                color: AppThemeColors.border(context).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              width: w * fillFrac,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Positioned(
              left: ((w * markFrac) - 1).clamp(0.0, w - 2),
              child: Container(
                width: 2,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _planStepRow(int i, String text, bool done) {
    return InkWell(
      onTap: () => _togglePlanStep(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Text((i + 1).toString().padLeft(2, '0'),
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: done
                          ? AppThemeColors.textTertiary(context)
                          : AppColors.primary)),
            ),
            const SizedBox(width: 8),
            Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: done
                        ? AppColors.success
                        : AppThemeColors.borderBright(context),
                    width: 1.5),
                color: done
                    ? AppColors.success.withValues(alpha: 0.15)
                    : Colors.transparent,
              ),
              child: done
                  ? const Icon(Icons.check_rounded,
                      size: 12, color: AppColors.success)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      height: 1.4,
                      decoration: done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: done
                          ? AppThemeColors.textTertiary(context)
                          : AppThemeColors.text(context))),
            ),
          ],
        ),
      ),
    ).animate(delay: (60.ms * i)).fadeIn(duration: 320.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOut,
        );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final rpg = app.rpg;
    final week = _weekLogs();

    final resetActive = rpg.hasProgram('digital_reset');
    final todayAuto = rpg.digitalLog(DateTime.now())?['auto'] == true;

    final todayTotalMin = _social + _gaming + _youtube;
    final String heroValue;
    final String heroUnit;
    if (todayTotalMin >= 60) {
      heroValue = (todayTotalMin / 60).toStringAsFixed(1);
      heroUnit = 'HRS';
    } else {
      heroValue = '$todayTotalMin';
      heroUnit = 'MIN';
    }
    final planTargets = Map<String, dynamic>.from(
        (rpg.digitalPlan['targets'] as Map?) ?? {});
    int tgtOf(String k) => ((planTargets[k] as num?) ?? 0).toInt();
    final targetMin = tgtOf('social') + tgtOf('gaming') + tgtOf('youtube');

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Digital Control',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _head('01', 'Today'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _blockColor(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(heroValue,
                            softWrap: true,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.5,
                                height: 1.0,
                                color: AppThemeColors.text(context))),
                        const SizedBox(width: 8),
                        Text(heroUnit + ' ON SCREEN',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color:
                                    AppThemeColors.textTertiary(context))),
                      ],
                    ).animate(delay: 80.ms).fadeIn(duration: 420.ms).slideY(
                          begin: -0.2,
                          end: 0,
                          duration: 420.ms,
                          curve: Curves.easeOutCubic,
                        ),
                    const SizedBox(height: 10),
                    Text(
                      targetMin > 0
                          ? 'Target ${(targetMin / 60).toStringAsFixed(1)}h a day. Close the gap.'
                          : 'No target yet. Build a plan and one lands here.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          height: 1.4,
                          color: AppThemeColors.textTertiary(context)),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(
                    begin: 0.08,
                    end: 0,
                    duration: 400.ms,
                    curve: Curves.easeOut,
                  ),
              const SizedBox(height: AppLayout.lg),
              _head('02', 'Screen Time Access'),
              _screenTimeSection(),
              if (!_checking && !_hasAccess) ...[
                const SizedBox(height: AppLayout.xs),
                Text('Grant access first. Plans use your real usage.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        height: 1.45,
                        color: AppThemeColors.textTertiary(context))),
              ],
              const SizedBox(height: AppLayout.sectionGap),
              _head('03', 'Your Plan'),
              _buildPlanSection(app),
              const SizedBox(height: AppLayout.sectionGap),
              _head('04', todayAuto ? 'Manual adjust' : 'Log Today'),
              Column(
                children: [
                  _logRow('Social media', _social, 15, 0),
                  _hairline(),
                  _logRow('Gaming', _gaming, 15, 1),
                  _hairline(),
                  _logRow('YouTube', _youtube, 15, 2),
                  _hairline(),
                  _logRow('Focus time', _focus, 30, 3),
                ],
              ),
              const SizedBox(height: AppLayout.md),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Text('Save today',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('05', 'This Week'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _blockColor(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final e in week)
                          Column(
                            children: [
                              Container(
                                width: 20,
                                height: 96,
                                alignment: Alignment.bottomCenter,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: e['log'] == null
                                      ? AppThemeColors.border(context)
                                          .withValues(alpha: 0.25)
                                      : null,
                                ),
                                child: e['log'] == null
                                    ? Icon(Icons.check_rounded,
                                        size: 12,
                                        color: AppThemeColors.textTertiary(
                                            context))
                                    : ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(5),
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: Builder(builder: (_) {
                                            final log = e['log']
                                                as Map<String, dynamic>;
                                            final segments = [
                                              (log['focus'] as num?)
                                                      ?.toInt() ??
                                                  0,
                                              (log['youtube'] as num?)
                                                      ?.toInt() ??
                                                  0,
                                              (log['gaming'] as num?)
                                                      ?.toInt() ??
                                                  0,
                                              (log['social'] as num?)
                                                      ?.toInt() ??
                                                  0,
                                            ]
                                                .where((m) => m > 0)
                                                .toList();
                                            if (segments.isEmpty) {
                                              return const SizedBox.shrink();
                                            }
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              verticalDirection:
                                                  VerticalDirection.up,
                                              children: [
                                                for (final m in segments)
                                                  Expanded(
                                                    flex: m,
                                                    child: Container(
                                                        color: AppColors
                                                            .primary),
                                                  ),
                                              ],
                                            );
                                          }),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              Text(_dayName(e['day'] as DateTime),
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppThemeColors.textTertiary(
                                          context))),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: AppLayout.md),
                    Text(
                        'Total screen time per day. Focus minutes included.',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            height: 1.35,
                            color: AppThemeColors.textTertiary(context))),
                  ],
                ),
              ).animate(delay: 120.ms).fadeIn(duration: 420.ms).slideY(
                    begin: 0.1,
                    end: 0,
                    duration: 420.ms,
                    curve: Curves.easeOut,
                  ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('06', 'Patterns'),
              _patternsSection(week),
              const SizedBox(height: AppLayout.sectionGap),
              _head('07', 'Program'),
              if (!resetActive)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Digital Reset \u00B7 21 days',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      AppThemeColors.text(context))),
                          const SizedBox(height: 2),
                          Text('Cut screen time step by step.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppThemeColors
                                      .textSecondary(context))),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await context
                            .read<AppState>()
                            .addProgramFromCatalog('digital_reset');
                        if (mounted) setState(() {});
                      },
                      child: Text('Add',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ),
                  ],
                )
              else ..._resetProgress(rpg),
              const SizedBox(height: AppLayout.xl),
              Text('Usage statistics are processed on this device only.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.4,
                      color: AppThemeColors.textTertiary(context))),
              const SizedBox(height: AppLayout.xl),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _resetProgress(StriveRpg rpg) {
    final p = rpg.programById('digital_reset');
    if (p == null) return [];
    if (p['status'] == 'completed') {
      return [
        Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                size: 20, color: AppColors.success),
            const SizedBox(width: 10),
            Text('Digital Reset completed.',
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context))),
          ],
        ),
      ];
    }
    final pct = (rpg.programProgress(p) * 100).round();
    final mi = rpg.currentMissionIndex(p);
    final nextTitle = mi >= 0
        ? StriveRpg.missionsOf('digital_reset')[mi]['title'] as String
        : null;
    return [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Digital Reset \u00B7 $pct% complete',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                if (nextTitle != null) ...[
                  const SizedBox(height: 2),
                  Text('Next mission: $nextTitle',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          height: 1.35,
                          color:
                              AppThemeColors.textSecondary(context))),
                ],
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: pct / 100,
                    minHeight: 5,
                    backgroundColor:
                        AppThemeColors.border(context).withValues(alpha: 0.5),
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
  }
}
