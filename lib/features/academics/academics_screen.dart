import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/models/task_model.dart';
import '../../data/providers/app_state.dart';
import 'academic_forms.dart';

class AcademicsScreen extends StatefulWidget {
  const AcademicsScreen({super.key});

  @override
  State<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends State<AcademicsScreen> {
  static const List<String> _grades = ['A', 'B', 'C', 'D', 'F'];
  static const Map<String, double> _gradePoints = {
    'A': 4, 'B': 3, 'C': 2, 'D': 1, 'F': 0,
  };

  List<Map<String, dynamic>> _subjects(Map<String, dynamic> acad) =>
      ((acad['subjects'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  List<Map<String, dynamic>> _exams(Map<String, dynamic> acad) =>
      ((acad['exams'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  Future<void> _persist(List<Map<String, dynamic>> subjects,
      List<Map<String, dynamic>> exams) async {
    await context.read<AppState>().rpg.setAcademics({
      'subjects': subjects,
      'exams': exams,
    });
    if (mounted) setState(() {});
  }

  void _cycleGrade(int index) {
    final app = context.read<AppState>();
    final acad = app.rpg.academics;
    final subjects = _subjects(acad);
    final cur = (subjects[index]['grade'] ?? 'F') as String;
    final next = _grades[(_grades.indexOf(cur) + 1) % _grades.length];
    subjects[index]['grade'] = next;
    _persist(subjects, _exams(acad));
  }

  Future<void> _openExamForm() async {
    final exam = await Navigator.push<Map<String, dynamic>>(
      context,
      SlideUpRoute<Map<String, dynamic>>(page: const ExamFormPage()),
    );
    if (exam == null) return;
    final app = context.read<AppState>();
    final acad = app.rpg.academics;
    final exams = _exams(acad)..add(exam);
    await _persist(_subjects(acad), exams);
  }

  Future<void> _openSubjectForm() async {
    final subject = await Navigator.push<Map<String, dynamic>>(
      context,
      SlideUpRoute<Map<String, dynamic>>(page: const SubjectFormPage()),
    );
    if (subject == null) return;
    final app = context.read<AppState>();
    final acad = app.rpg.academics;
    final subjects = _subjects(acad)..add(subject);
    await _persist(subjects, _exams(acad));
  }

  void _confirmDeleteExam(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppThemeColors.surface(context),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
                color: AppThemeColors.border(context), width: 0.5)),
        title: Text('Remove exam?',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                Text('Cancel', style: GoogleFonts.poppins(fontSize: 13)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final app = context.read<AppState>();
              final acad = app.rpg.academics;
              final exams = _exams(acad)..removeAt(index);
              _persist(_subjects(acad), exams);
            },
            child: Text('Remove',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  int _daysLeft(String dateIso) {
    final d = DateTime.tryParse(dateIso);
    if (d == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return d.difference(today).inDays.clamp(0, 9999);
  }

  Color _countdownColor(int days) => days <= 7
      ? AppColors.danger
      : (days <= 14 ? AppColors.warning : AppThemeColors.textTertiary(context));

  Widget _head(String index, String title, {Widget? trailing}) => Padding(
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
            if (trailing != null) trailing,
          ],
        ),
      );

  Widget _addButton(String tooltip, VoidCallback onTap) => Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25), width: 1),
            ),
            child: const Icon(Icons.add_rounded,
                size: 21, color: AppColors.primary),
          ),
        ),
      );

  Widget _hairline() => Divider(
      height: 1,
      thickness: 0.5,
      color: AppThemeColors.border(context).withValues(alpha: 0.6));

  Color _blockColor(BuildContext context) =>
      AppThemeColors.isDark(context)
          ? const Color(0xFF211E1A)
          : AppThemeColors.card(context);

  bool get _examSoon {
    final rpg = context.read<AppState>().rpg;
    for (final e in _exams(rpg.academics)) {
      final d = DateTime.tryParse((e['dateIso'] ?? '') as String);
      if (d == null) continue;
      final days = d.difference(DateTime.now()).inDays;
      if (days >= 0 && days <= 14) return true;
    }
    return false;
  }

  bool get _noRecentAcademicXp {
    final rpg = context.read<AppState>().rpg;
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    for (final e in rpg.xpEvents) {
      if ((e['attr'] ?? '') != 'academics') continue;
      final t = DateTime.tryParse((e['t'] ?? '') as String);
      if (t != null && t.isAfter(cutoff)) return false;
    }
    return true;
  }

  Future<void> _openStudyQuestForm() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      SlideUpRoute<Map<String, dynamic>>(page: const AddStudyQuestPage()),
    );
    if (result == null) return;
    final app = context.read<AppState>();
    await app.addTask(TaskModel(
      id: app.generateId(),
      title: result['title'] as String,
      category: 'Study',
      deadline: DateTime.now(),
      priority: 'Medium',
      difficulty: result['difficulty'] as String,
    ));
  }

  Widget _examRow(Map<String, dynamic> exam, {bool hero = false}) {
    final days = _daysLeft((exam['dateIso'] ?? '') as String);
    if (hero) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(((exam['subject'] ?? '') as String).toUpperCase(),
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppThemeColors.textTertiary(context))),
                const SizedBox(height: 6),
                Text(exam['name']?.toString() ?? '',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: AppThemeColors.text(context))),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$days',
                  style: GoogleFonts.poppins(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                      height: 1.0,
                      color: AppThemeColors.text(context))),
              const SizedBox(width: 6),
              Text('DAYS',
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context))),
            ],
          ),
        ],
      ).animate(delay: 80.ms).fadeIn(duration: 420.ms).slideY(
            begin: 0.08,
            end: 0,
            duration: 420.ms,
            curve: Curves.easeOut,
          );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Expanded(
              child: Text('${exam['name']} \u00B7 ${exam['subject']}',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.textSecondary(context))),
            ),
            const SizedBox(width: 8),
            Text('$days days',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _countdownColor(days))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final rpg = app.rpg;
    final acad = rpg.academics;
    final subjects = _subjects(acad);
    final exams = _exams(acad);
    final studyQuests =
        app.todayQuests.where((q) => q['attr'] == 'academics').toList();
    var gpaLine = '';
    if (subjects.isNotEmpty) {
      var sum = 0.0;
      for (final s in subjects) {
        sum += _gradePoints[(s['grade'] ?? 'F') as String] ?? 0.0;
      }
      gpaLine = 'GPA ${(sum / subjects.length).toStringAsFixed(1)} of 4.0';
    }
    final showBanner =
        _examSoon && _noRecentAcademicXp && !rpg.hasProgram('exam_prep');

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
        title: Text('Academics',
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
              _head('01', 'Next Exam',
                  trailing: _addButton('Add exam', _openExamForm)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _blockColor(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                          alpha: AppThemeColors.isDark(context) ? 0.22 : 0.045),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: exams.isEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('No exams coming.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppThemeColors.text(context))),
                          const SizedBox(height: 4),
                          Text('Breathe. Stack the small reps instead.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  height: 1.4,
                                  color:
                                      AppThemeColors.textTertiary(context))),
                        ],
                      )
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onLongPress: () => _confirmDeleteExam(0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _examRow(exams[0], hero: true),
                            for (var i = 1; i < exams.length; i++) ...[
                              const SizedBox(height: AppLayout.md),
                              _hairline(),
                              _examRow(exams[i]),
                            ],
                          ],
                        ),
                      ),
              ).animate().fadeIn(duration: 400.ms).slideY(
                    begin: 0.08,
                    end: 0,
                    duration: 400.ms,
                    curve: Curves.easeOut,
                  ),
              if (showBanner) ...[
                const SizedBox(height: AppLayout.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                            'Exams close. Start Exam Preparation?',
                            softWrap: true,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                                color: AppThemeColors.text(context))),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () async {
                          await context
                              .read<AppState>()
                              .addProgramFromCatalog('exam_prep');
                          if (mounted) setState(() {});
                        },
                        child: Text('Start',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppLayout.sectionGap),
              _head('02', 'Subjects & Grades',
                  trailing: _addButton('Add subject', _openSubjectForm))
                  .animate(delay: 120.ms)
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.2, end: 0, duration: 400.ms),
              if (subjects.isEmpty)
                Text('No subjects yet. Track what you are taking.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.45,
                        color: AppThemeColors.textSecondary(context)))
              else ...[
                for (var i = 0; i < subjects.length; i++) ...[
                  AppSurface(
                    showShadow: true,
                    borderRadius: 20,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    onTap: () => _cycleGrade(i),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ((subjects[i]['grade'] ?? 'F') as String == 'F'
                                    ? AppColors.danger
                                    : AppColors.primary)
                                .withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                              (subjects[i]['grade'] ?? 'F') as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                  color: (subjects[i]['grade'] ?? 'F') as String == 'F'
                                      ? AppColors.danger
                                      : AppColors.primary)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(subjects[i]['name'] as String,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppThemeColors.text(context))),
                        ),
                        Icon(Icons.repeat_rounded,
                            size: 17,
                            color: AppThemeColors.textTertiary(context)),
                      ],
                    ),
                  ).animate(delay: (60.ms * i)).fadeIn(duration: 320.ms).slideY(
                        begin: 0.12,
                        end: 0,
                        duration: 320.ms,
                        curve: Curves.easeOut,
                      ),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: AppLayout.md),
                  child: Text(
                      gpaLine.isEmpty
                          ? 'Grades land here once subjects exist.'
                          : gpaLine,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          height: 1.4,
                          color:
                              AppThemeColors.textTertiary(context))),
                ),
              ],
              InkWell(
                onTap: _openSubjectForm,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded,
                              size: 19, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Text('Add subject',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppLayout.sectionGap),
              _head('03', 'Study Plan')
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.2, end: 0, duration: 400.ms),
              if (studyQuests.isEmpty)
                Text('Nothing assigned today. Rest earns the next rep.',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.45,
                        color:
                            AppThemeColors.textSecondary(context)))
              else
                for (var i = 0; i < studyQuests.length; i++) ...[
                  AppSurface(
                    showShadow: true,
                    borderRadius: 20,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    onTap: () async {
                      await app.completeQuest(studyQuests[i]);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppThemeColors.textTertiary(context)
                                  .withValues(alpha: 0.55),
                              width: 1.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(studyQuests[i]['title'] as String,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppThemeColors.text(context))),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('+${studyQuests[i]['xp']} XP',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent)),
                        ),
                      ],
                    ),
                  ),
                ],

              InkWell(
                onTap: _openStudyQuestForm,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded,
                              size: 19, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Text('Add study quest',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppLayout.xl),
            ],
          ),
        ),
      ),
    );
  }
}
