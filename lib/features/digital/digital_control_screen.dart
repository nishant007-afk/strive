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
import 'widgets/screen_time_access_section.dart';
import 'widgets/digital_plan_section.dart';
import 'widgets/digital_patterns_section.dart';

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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(index,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppThemeColors.text(context))),
            ),
          ],
        ),
      );

  Widget _hairline() => Divider(
      height: 1,
      thickness: 0.5,
      color: AppThemeColors.border(context).withValues(alpha: 0.6));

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
            width: 66,
            child: Text('$value min',
                textAlign: TextAlign.end,
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppThemeColors.text(context))),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: 'Subtract $step min',
            child: GestureDetector(
              onTap: () => _step(which, -step),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppThemeColors.card(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 1),
                ),
                child: Icon(Icons.remove_rounded,
                    size: 18, color: AppThemeColors.textSecondary(context)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Add $step min',
            child: GestureDetector(
              onTap: () => _step(which, step),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add_rounded,
                    size: 18, color: AppColors.primary),
              ),
            ),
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
      final appState = context.read<AppState>();
      final rpg = appState.rpg;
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
              'Authorization': 'Bearer ${appState.authToken ?? ''}',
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
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _head('01', 'Today'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(heroValue,
                            softWrap: true,
                            style: GoogleFonts.poppins(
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
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScreenTimeAccessSection(
                      checking: _checking,
                      hasAccess: _hasAccess,
                      onOpenSettings: _openUsageSettings,
                      onSync: _sync,
                    ),
                    if (!_checking && !_hasAccess) ...[
                      const SizedBox(height: AppLayout.xs),
                      Text('Grant access first. Plans use your real usage.',
                          softWrap: true,
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              height: 1.45,
                              color: AppThemeColors.textTertiary(context))),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('03', 'Your Plan'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: DigitalPlanSection(
                  plan: app.rpg.digitalPlan,
                  actualAvg: _actualAvg(),
                  hasAccess: _hasAccess,
                  planBusy: _planBusy,
                  onGeneratePlan: _generatePlan,
                  onClearPlan: _clearPlan,
                  onAccessDenied: _showAccessToast,
                  onToggleStep: _togglePlanStep,
                ),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('04', todayAuto ? 'Manual adjust' : 'Log Today'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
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
              ),
              const SizedBox(height: AppLayout.md),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                  ),
                  child: Text('Save today',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('05', 'This Week'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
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
                                            final segments = <(int, Color)>[
                                              (
                                                (log['focus'] as num?)
                                                        ?.toInt() ??
                                                    0,
                                                AppColors.success
                                              ),
                                              (
                                                (log['youtube'] as num?)
                                                        ?.toInt() ??
                                                    0,
                                                AppColors.danger
                                              ),
                                              (
                                                (log['gaming'] as num?)
                                                        ?.toInt() ??
                                                    0,
                                                AppColors.accent
                                              ),
                                              (
                                                (log['social'] as num?)
                                                        ?.toInt() ??
                                                    0,
                                                AppColors.primary
                                              ),
                                            ].where((s) => s.$1 > 0).toList();
                                            if (segments.isEmpty) {
                                              return const SizedBox.shrink();
                                            }
                                            return Column(
                                              mainAxisSize: MainAxisSize.max,
                                              verticalDirection:
                                                  VerticalDirection.up,
                                              children: [
                                                for (final s in segments)
                                                  Expanded(
                                                    flex: s.$1,
                                                    child: Container(color: s.$2),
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
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        for (final legend in [
                          ('Focus', AppColors.success),
                          ('YouTube', AppColors.danger),
                          ('Gaming', AppColors.accent),
                          ('Social', AppColors.primary),
                        ])
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: legend.$2,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(legend.$1,
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppThemeColors.textSecondary(context))),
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
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: DigitalPatternsSection(week: week),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('07', 'Program'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                  ],
                ),
              ),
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
