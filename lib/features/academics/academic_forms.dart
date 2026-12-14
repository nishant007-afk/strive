import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';

class _FormShell extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool saveEnabled;
  final String saveLabel;
  final VoidCallback onSave;

  const _FormShell({
    required this.title,
    required this.children,
    required this.saveEnabled,
    required this.saveLabel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(title,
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
            children: children,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
              AppLayout.sm, AppLayout.pageHorizontal, AppLayout.md),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: saveEnabled ? onSave : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppThemeColors.border(context).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(saveLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String hint, BuildContext context) =>
    InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
          fontSize: 14, color: AppThemeColors.textTertiary(context)),
      filled: true,
      fillColor: AppThemeColors.card(context),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppThemeColors.border(context))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.4)),
    );

Widget _fieldLabel(BuildContext context, String label) => Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.sm),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppThemeColors.textSecondary(context))),
    );

class ExamFormPage extends StatefulWidget {
  const ExamFormPage({super.key});

  @override
  State<ExamFormPage> createState() => _ExamFormPageState();
}

class _ExamFormPageState extends State<ExamFormPage> {
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  bool get _ready =>
      _nameController.text.trim().isNotEmpty &&
      _subjectController.text.trim().isNotEmpty &&
      _date != null;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = d);
  }

  void _save() {
    if (!_ready) return;
    Navigator.pop(context, {
      'name': _nameController.text.trim(),
      'subject': _subjectController.text.trim(),
      'dateIso': _date!.toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormShell(
      title: 'Add exam',
      saveEnabled: _ready,
      saveLabel: 'Save exam',
      onSave: _save,
      children: [
        _fieldLabel(context, 'Name'),
        TextField(
          controller: _nameController,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppThemeColors.text(context)),
          decoration: _fieldDecoration('Exam name', context),
        ),
        const SizedBox(height: AppLayout.lg),
        _fieldLabel(context, 'Subject'),
        TextField(
          controller: _subjectController,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppThemeColors.text(context)),
          decoration: _fieldDecoration('Subject', context),
        ),
        const SizedBox(height: AppLayout.lg),
        _fieldLabel(context, 'Date'),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppThemeColors.border(context), width: 0.5),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              _date == null
                  ? 'Pick date'
                  : '${_date!.day}/${_date!.month}/${_date!.year}',
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _date == null
                      ? AppThemeColors.textTertiary(context)
                      : AppThemeColors.text(context)),
            ),
          ),
        ),
      ],
    );
  }
}

class SubjectFormPage extends StatefulWidget {
  const SubjectFormPage({super.key});

  @override
  State<SubjectFormPage> createState() => _SubjectFormPageState();
}

class _SubjectFormPageState extends State<SubjectFormPage> {
  static const List<String> _grades = ['A', 'B', 'C', 'D', 'F'];

  final _nameController = TextEditingController();
  String? _grade;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _ready =>
      _nameController.text.trim().isNotEmpty && _grade != null;

  Color _gradeColor(String g) {
    switch (g) {
      case 'A':
        return AppColors.success;
      case 'B':
        return AppColors.accent;
      case 'C':
        return AppColors.warning;
      case 'D':
        return AppColors.secondary;
      default:
        return AppColors.danger;
    }
  }

  void _save() {
    if (!_ready) return;
    Navigator.pop(context, {
      'name': _nameController.text.trim(),
      'grade': _grade,
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormShell(
      title: 'Add subject',
      saveEnabled: _ready,
      saveLabel: 'Save subject',
      onSave: _save,
      children: [
        _fieldLabel(context, 'Name'),
        TextField(
          controller: _nameController,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppThemeColors.text(context)),
          decoration: _fieldDecoration('e.g. Mathematics', context),
        ),
        const SizedBox(height: AppLayout.lg),
        _fieldLabel(context, 'Grade'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in _grades)
              GestureDetector(
                onTap: () => setState(() => _grade = g),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: _grade == g
                        ? _gradeColor(g).withValues(alpha: 0.15)
                        : AppThemeColors.card(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _grade == g
                          ? _gradeColor(g)
                          : AppThemeColors.border(context),
                      width: _grade == g ? 1.2 : 0.5,
                    ),
                  ),
                  child: Text(g,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: _grade == g
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: _grade == g
                              ? _gradeColor(g)
                              : AppThemeColors.textSecondary(context))),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class AddStudyQuestPage extends StatefulWidget {
  const AddStudyQuestPage({super.key});

  @override
  State<AddStudyQuestPage> createState() => _AddStudyQuestPageState();
}

class _AddStudyQuestPageState extends State<AddStudyQuestPage> {
  static const List<String> _difficulties = ['Easy', 'Medium', 'Hard'];

  final _titleController = TextEditingController();
  String _difficulty = 'Medium';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _ready => _titleController.text.trim().isNotEmpty;

  void _save() {
    if (!_ready) return;
    Navigator.pop(context, {
      'title': _titleController.text.trim(),
      'difficulty': _difficulty,
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormShell(
      title: 'Add study quest',
      saveEnabled: _ready,
      saveLabel: 'Save quest',
      onSave: _save,
      children: [
        _fieldLabel(context, 'Quest'),
        TextField(
          controller: _titleController,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppThemeColors.text(context)),
          decoration: _fieldDecoration('What will you study?', context),
        ),
        const SizedBox(height: AppLayout.lg),
        _fieldLabel(context, 'Difficulty'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in _difficulties)
              GestureDetector(
                onTap: () => setState(() => _difficulty = d),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _difficulty == d
                        ? AppColors.study.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _difficulty == d
                          ? AppColors.study
                          : AppThemeColors.border(context),
                      width: _difficulty == d ? 1.2 : 0.5,
                    ),
                  ),
                  child: Text(d,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: _difficulty == d
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: _difficulty == d
                              ? AppColors.study
                              : AppThemeColors.textSecondary(context))),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
