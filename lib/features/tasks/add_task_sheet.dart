import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../data/providers/app_state.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../widgets/animated_overlay.dart';
import 'package:strive/core/theme/app_layout.dart';

class AddTaskSheet extends StatefulWidget {
  final TaskModel? editTask;

  const AddTaskSheet({super.key, this.editTask});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _priority = 'Medium';
  String _category = 'Custom';
  String _difficulty = 'Medium';
  int _estimatedMinutes = 30;
  DateTime? _deadline;
  bool _isRecurring = false;

  @override
  void initState() {
    super.initState();
    if (widget.editTask != null) {
      final t = widget.editTask!;
      _titleController.text = t.title;
      _descriptionController.text = t.description;
      _priority = t.priority;
      _category = t.category;
      _difficulty = t.difficulty;
      _estimatedMinutes = t.estimatedMinutes;
      _deadline = t.deadline;
      _isRecurring = t.isRecurring;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int _getXpForDifficulty() {
    switch (_difficulty) {
      case 'Easy':
        return 10;
      case 'Medium':
        return 20;
      case 'Hard':
        return 40;
      case 'Expert':
        return 60;
      default:
        return 20;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          widget.editTask != null ? 'Edit Quest' : 'New Quest',
          style: GoogleFonts.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppThemeColors.text(context),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close_rounded,
              color: AppThemeColors.textSecondary(context)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    _buildTextField(
                      controller: _titleController,
                      label: 'Quest Title',
                      hint: 'What do you need to do?',
                      icon: Icons.title_rounded,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description (optional)',
                      hint: 'Add details...',
                      icon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),

                    // Priority
                    _buildSectionLabel('Priority'),
                    const SizedBox(height: 8),
                    Row(
                      children: AppConstants.priorities.map((p) {
                        final isSelected = _priority == p;
                        final color = AppColors.getPriorityColor(p);
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _priority = p),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? color.withValues(alpha: 0.15)
                                    : AppThemeColors.card(context),
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                border: Border.all(
                                  color: isSelected
                                      ? color
                                      : AppThemeColors.border(context),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  p,
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? color
                                        : AppThemeColors.textSecondary(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Category
                    _buildSectionLabel('Category'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.categories.map((c) {
                        final isSelected = _category == c;
                        final color = AppColors.getCategoryColor(c);
                        return GestureDetector(
                          onTap: () => setState(() => _category = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.15)
                                  : AppThemeColors.card(context),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : AppThemeColors.border(context),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              c,
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: isSelected
                                    ? color
                                    : AppThemeColors.textSecondary(context),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Difficulty
                    _buildSectionLabel('Difficulty'),
                    const SizedBox(height: 8),
                    Row(
                      children: AppConstants.difficulties.map((d) {
                        final isSelected = _difficulty == d;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _difficulty = d),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withValues(alpha: 0.15)
                                    : AppThemeColors.card(context),
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppThemeColors.border(context),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  d,
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppThemeColors.textSecondary(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: _getXpForDifficulty().toDouble()),
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          builder: (_, v, __) => Text(
                            '+${v.round()} XP',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Deadline
                    _buildSectionLabel('Deadline'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _deadline ??
                              DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme:
                                    Theme.of(context).colorScheme.copyWith(
                                          primary: AppColors.primary,
                                        ),
                                dialogTheme: DialogThemeData(
                                    backgroundColor:
                                        AppThemeColors.card(context)),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) setState(() => _deadline = date);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: AppColors.primary, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              _deadline != null
                                  ? DateFormat('MMM d, yyyy').format(_deadline!)
                                  : 'Set deadline',
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                color: _deadline != null
                                    ? AppThemeColors.text(context)
                                    : AppThemeColors.textTertiary(context),
                              ),
                            ),
                            const Spacer(),
                            if (_deadline != null)
                              IconButton(
                                onPressed: () =>
                                    setState(() => _deadline = null),
                                icon: Icon(Icons.close_rounded,
                                    size: 18,
                                    color:
                                        AppThemeColors.textTertiary(context)),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.trim().isEmpty) {
                      AnimatedOverlay.showError(context, 'Enter a quest title');
                      return;
                    }

                    final task = TaskModel(
                      id: widget.editTask?.id ?? appState.generateId(),
                      title: _titleController.text,
                      description: _descriptionController.text,
                      priority: _priority,
                      category: _category,
                      difficulty: _difficulty,
                      estimatedMinutes: _estimatedMinutes,
                      deadline: _deadline,
                      isRecurring: _isRecurring,
                      xpReward: _getXpForDifficulty(),
                      state: widget.editTask?.state ?? 'Not Started',
                      createdAt: widget.editTask?.createdAt,
                    );

                    if (widget.editTask != null) {
                      appState.updateTask(task);
                    } else {
                      appState.addTask(task);
                    }

                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _getXpForDifficulty().toDouble()),
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    builder: (_, v, __) => Text(
                      widget.editTask != null
                          ? 'Update Quest • +${v.round()} XP'
                          : '+ Create Quest • +${v.round()} XP',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppThemeColors.textSecondary(context),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.manrope(color: AppThemeColors.text(context)),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: maxLines == 1
                ? Icon(icon, color: AppColors.primary, size: 20)
                : null,
            filled: true,
            fillColor: AppThemeColors.card(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: AppThemeColors.border(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: AppThemeColors.border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            hintStyle: GoogleFonts.manrope(
                color: AppThemeColors.textTertiary(context)),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppThemeColors.text(context),
      ),
    );
  }
}
