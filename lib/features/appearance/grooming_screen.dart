import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class GroomingScreen extends StatefulWidget {
  const GroomingScreen({super.key});

  @override
  State<GroomingScreen> createState() => _GroomingScreenState();
}

class _GroomingScreenState extends State<GroomingScreen> {
  static const List<(String, String, String, String)> _guide = [
    (
      'Hair',
      'Pick a wash schedule your scalp agrees with and stick to it.',
      'Book trims regularly before the shape falls apart.',
      'Use less product than you think, matte finish over shine.'
    ),
    (
      'Facial hair',
      'Choose a lane: clean shave daily or a kept beard.',
      'Define your neckline, leave cheek lines natural.',
      'Use sharp blades only and shave after a warm shower.'
    ),
    (
      'Hygiene',
      'Shower daily and always after sport.',
      'Brush twice a day and cover your tongue.',
      'Fresh clothes every day, deodorant every morning.'
    ),
    (
      'Fragrance',
      'One or two sprays on skin, never on clothes.',
      'Do not rub it in, that crushes the scent.',
      'Stick to one signature scent instead of many.'
    ),
    (
      'Nails',
      'Trim them weekly, straight across.',
      'File edges so nothing snags.',
      'Keep them clean underneath, people notice hands.'
    ),
  ];

  static const List<(String, String)> _tasks = [
    ('g_shower', 'Shower and fresh clothes'),
    ('g_oral', 'Brushing morning and night'),
    ('g_hair', 'Hair washed and styled'),
    ('g_face', 'Face washed morning and night'),
    ('g_nails', 'Nails trimmed and clean'),
    ('g_scent', 'Deodorant and light fragrance'),
  ];

  Map<String, dynamic> get _log =>
      context.read<AppState>().rpg.groomingLog;

  bool _isDoneToday(String taskId) {
    final iso = _log[taskId] as String?;
    if (iso == null) return false;
    final d = DateTime.tryParse(iso);
    if (d == null) return false;
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Future<void> _toggle(String taskId) async {
    final app = context.read<AppState>();
    final log = Map<String, dynamic>.from(app.rpg.groomingLog);
    final done = _isDoneToday(taskId);
    if (done) {
      log.remove(taskId);
    } else {
      log[taskId] = DateTime.now().toIso8601String();
    }
    await app.rpg.saveGrooming(log);
    if (mounted) setState(() {});
  }

  int _streak() {
    final log = _log;
    final days = <DateTime>{};
    log.forEach((_, v) {
      final d = DateTime.tryParse(v?.toString() ?? '');
      if (d != null) days.add(DateTime(d.year, d.month, d.day));
    });
    if (days.isEmpty) return 0;
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!days.contains(day)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(day)) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  Widget _hero(BuildContext context) {
    final doneCount =
        _tasks.where((t) => _isDoneToday(t.$1)).length;
    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_streak()}',
                    style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 8),
                Text('Day streak',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$doneCount/${_tasks.length}',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: doneCount == _tasks.length
                          ? AppColors.success
                          : AppThemeColors.text(context))),
              const SizedBox(height: 8),
              Text('Today',
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _guideLine(int number, String text) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Text(number.toString().padLeft(2, '0'),
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    height: 1.7,
                    color: AppThemeColors.textTertiary(context))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(text,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.45,
                      color: AppThemeColors.textSecondary(context))),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guideWidgets = <Widget>[];
    for (var i = 0; i < _guide.length; i++) {
      final section = _guide[i];
      if (i > 0) guideWidgets.add(const SizedBox(height: 28));
      guideWidgets.add(_Eyebrow(section.$1));
      guideWidgets.add(_guideLine(1, section.$2));
      guideWidgets.add(_guideLine(2, section.$3));
      guideWidgets.add(_guideLine(3, section.$4));
    }
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text('Grooming',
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
              _hero(context),
              const SizedBox(height: 28),
              ...guideWidgets,
              const SizedBox(height: 28),
              const _Eyebrow('This Week'),
              Column(
                children: [
                  for (var i = 0; i < _tasks.length; i++)
                    AppSurface(
                      showShadow: true,
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 12),
                      onTap: () => _toggle(_tasks[i].$1),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: _isDoneToday(_tasks[i].$1)
                                  ? AppColors.success
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _isDoneToday(_tasks[i].$1)
                                    ? AppColors.success
                                    : AppThemeColors.textTertiary(context)
                                        .withValues(alpha: 0.55),
                                width: 1.8,
                              ),
                            ),
                            child: _isDoneToday(_tasks[i].$1)
                                ? const Icon(Icons.check_rounded,
                                    size: 18, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(_tasks[i].$2,
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    decoration: _isDoneToday(_tasks[i].$1)
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: _isDoneToday(_tasks[i].$1)
                                        ? AppThemeColors.textSecondary(context)
                                        : AppThemeColors.text(context))),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String title;

  const _Eyebrow(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppThemeColors.text(context))),
    );
  }
}
