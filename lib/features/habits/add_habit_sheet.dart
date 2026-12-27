import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/habit_model.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/animated_overlay.dart';
import 'package:strive/core/theme/app_layout.dart';

class AddHabitSheet extends StatefulWidget {
  final HabitModel? editHabit;

  const AddHabitSheet({super.key, this.editHabit});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final _nameController = TextEditingController();
  String _selectedIcon = '';
  String _category = 'Custom';
  String _frequency = 'Daily';
  String _difficulty = 'Medium';
  int _targetPerDay = 1;
  bool _showAllIcons = false;

  static const Map<String, IconData> _allIcons = {
    'water_drop': Icons.water_drop_rounded,
    'book': Icons.menu_book_rounded,
    'fitness': Icons.fitness_center_rounded,
    'bedtime': Icons.bedtime_rounded,
    'self_improvement': Icons.self_improvement_rounded,
    'restaurant': Icons.restaurant_rounded,
    'directions_walk': Icons.directions_walk_rounded,
    'code': Icons.code_rounded,
    'brush': Icons.brush_rounded,
    'music_note': Icons.music_note_rounded,
    'checkroom': Icons.checkroom_rounded,
    'school': Icons.school_rounded,
    'local_fire_department': Icons.local_fire_department_rounded,
    'spa': Icons.spa_rounded,
    'monitor_heart': Icons.monitor_heart_rounded,
    'sports_gymnastics': Icons.sports_gymnastics_rounded,
    'rocket_launch': Icons.rocket_launch_rounded,
    'psychology': Icons.psychology_rounded,
    'health_and_safety': Icons.health_and_safety_rounded,
    'nightlight': Icons.nightlight_rounded,
    'wb_sunny': Icons.wb_sunny_rounded,
    'pets': Icons.pets_rounded,
    'cleaning_services': Icons.cleaning_services_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'computer': Icons.computer_rounded,
    'palette': Icons.palette_rounded,
    'camera_alt': Icons.camera_alt_rounded,
    'edit_note': Icons.edit_note_rounded,
    'emoji_events': Icons.emoji_events_rounded,
    'savings': Icons.savings_rounded,
    'forest': Icons.forest_rounded,
    'park': Icons.park_rounded,
    'local_cafe': Icons.local_cafe_rounded,
    'science': Icons.science_rounded,
    'engineering': Icons.engineering_rounded,
    'construction': Icons.construction_rounded,
    'agriculture': Icons.agriculture_rounded,
    'flight': Icons.flight_rounded,
    'hiking': Icons.hiking_rounded,
    'surfing': Icons.surfing_rounded,
    'sports_esports': Icons.sports_esports_rounded,
    'piano': Icons.piano_rounded,
    'headphones': Icons.headphones_rounded,
    'camera': Icons.camera_rounded,
  };

  List<String> get _visibleIcons {
    final keys = _allIcons.keys.toList();
    return _showAllIcons ? keys : keys.take(18).toList();
  }

  @override
  void initState() {
    super.initState();
    if (widget.editHabit != null) {
      final h = widget.editHabit!;
      _nameController.text = h.name;
      _selectedIcon = h.icon;
      _category = h.category;
      _frequency = h.frequency;
      _difficulty = h.difficulty;
      _targetPerDay = h.targetPerDay;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  int _getXpForDifficulty() {
    switch (_difficulty) {
      case 'Easy':
        return 10;
      case 'Medium':
        return 20;
      case 'Hard':
        return 30;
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
          widget.editHabit != null ? 'Edit Habit' : 'New Habit',
          style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppThemeColors.text(context)),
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Habit Name *',
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppThemeColors.textSecondary(context))),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      style: GoogleFonts.manrope(
                          color: AppThemeColors.text(context)),
                      decoration: InputDecoration(
                        hintText: 'e.g. Drink water, Read 30 mins',
                        filled: true,
                        fillColor: AppThemeColors.card(context),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: BorderSide(
                                color: AppThemeColors.border(context))),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: BorderSide(
                                color: AppThemeColors.border(context))),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 2)),
                        hintStyle: GoogleFonts.manrope(
                            color: AppThemeColors.textTertiary(context)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Icon Picker with Show All
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Icon',
                            style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppThemeColors.text(context))),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _showAllIcons = !_showAllIcons),
                          child: Text(_showAllIcons ? 'Show Less' : 'Show All',
                              style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 8,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8),
                      itemCount: _visibleIcons.length,
                      itemBuilder: (context, index) {
                        final iconKey = _visibleIcons[index];
                        final iconData = _allIcons[iconKey]!;
                        final isSelected = _selectedIcon == iconKey;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedIcon = iconKey),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  width: isSelected ? 2 : 0.5),
                            ),
                            child: Icon(iconData,
                                size: 20,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppThemeColors.textSecondary(context)),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    Text('Frequency',
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 8),
                    Row(
                      children: AppConstants.habitFrequencies.map((f) {
                        final isSelected = _frequency == f;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _frequency = f),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withValues(alpha: 0.15)
                                    : AppThemeColors.card(context),
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppThemeColors.border(context),
                                    width: isSelected ? 1.5 : 1),
                              ),
                              child: Center(
                                  child: Text(f,
                                      style: GoogleFonts.manrope(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppThemeColors.textSecondary(
                                                  context)))),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    Text('Difficulty',
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Easy', 'Medium', 'Hard'].map((d) {
                        final isSelected = _difficulty == d;
                        final color = d == 'Easy'
                            ? AppColors.success
                            : d == 'Medium'
                                ? AppColors.warning
                                : AppColors.danger;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _difficulty = d),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? color.withValues(alpha: 0.15)
                                    : AppThemeColors.card(context),
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                border: Border.all(
                                    color: isSelected
                                        ? color
                                        : AppThemeColors.border(context),
                                    width: isSelected ? 1.5 : 1),
                              ),
                              child: Center(
                                  child: Text(d,
                                      style: GoogleFonts.manrope(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isSelected
                                              ? color
                                              : AppThemeColors.textSecondary(
                                                  context)))),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    Text('Category',
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.categories.map((c) {
                        final isSelected = _category == c;
                        final color = AppColors.getCategoryColor(c);
                        return GestureDetector(
                          onTap: () => setState(() => _category = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.15)
                                  : AppThemeColors.card(context),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                  color: isSelected
                                      ? color
                                      : AppThemeColors.border(context),
                                  width: isSelected ? 1.5 : 1),
                            ),
                            child: Text(c,
                                style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    color: isSelected
                                        ? color
                                        : AppThemeColors.textSecondary(
                                            context))),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.pill)),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: _getXpForDifficulty().toDouble()),
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          builder: (_, v, __) => Text(
                              '+${v.round()} XP per completion',
                              style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.trim().isEmpty) {
                      AnimatedOverlay.showError(
                          context, 'Please enter a habit name');
                      return;
                    }
                    final habit = HabitModel(
                      id: widget.editHabit?.id ?? appState.generateId(),
                      name: _nameController.text,
                      icon: _selectedIcon,
                      category: _category,
                      frequency: _frequency,
                      difficulty: _difficulty,
                      xpReward: _getXpForDifficulty(),
                      targetPerDay: _targetPerDay,
                      currentStreak: widget.editHabit?.currentStreak ?? 0,
                      longestStreak: widget.editHabit?.longestStreak ?? 0,
                      completionHistory:
                          widget.editHabit?.completionHistory ?? [],
                      totalCompletions: widget.editHabit?.totalCompletions ?? 0,
                      createdAt: widget.editHabit?.createdAt,
                    );
                    if (widget.editHabit != null) {
                      appState.updateHabit(habit);
                    } else {
                      appState.addHabit(habit);
                    }
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill))),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _getXpForDifficulty().toDouble()),
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    builder: (_, v, __) => Text(
                        widget.editHabit != null
                            ? 'Update Habit • +${v.round()} XP'
                            : '+ Create Habit • +${v.round()} XP',
                        style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
