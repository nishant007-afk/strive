import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/models/habit_model.dart';
import '../../data/providers/app_state.dart';
import 'widgets/habit_card.dart';
import 'add_habit_sheet.dart';
import '../../widgets/skeleton_loader.dart';
import '../../widgets/action_feedback.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSelectionMode = false;
  bool _isLoading = false;
  final Set<String> _selectedHabitIds = {};
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) _selectedHabitIds.clear();
    });
  }

  void _toggleHabitSelection(String id) {
    setState(() {
      if (_selectedHabitIds.contains(id)) {
        _selectedHabitIds.remove(id);
        if (_selectedHabitIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedHabitIds.add(id);
      }
    });
  }

  void _deleteSelected(AppState appState) {
    for (final id in _selectedHabitIds) {
      appState.deleteHabit(id);
    }
    setState(() {
      _selectedHabitIds.clear();
      _isSelectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isLoading) return const ListSkeleton();
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final habits = appState.habits;
        final activeHabits = habits.where((h) => h.isActive).toList();
        final dailyHabits = activeHabits.where((h) => h.frequency == 'Daily').toList();
        final weeklyHabits = activeHabits.where((h) => h.frequency == 'Weekly').toList();
        final monthlyHabits = activeHabits.where((h) => h.frequency == 'Monthly').toList();
        final completedToday = activeHabits.where((h) => h.isCompletedToday).length;

        return SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Habits',
                        softWrap: true,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 30, fontWeight: FontWeight.w700, color: AppThemeColors.text(context))),
                    Row(
                      children: [
                        if (_isSelectionMode) ...[
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              _deleteSelected(appState);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.danger,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            if (_isSelectionMode) {
                              _toggleSelectionMode();
                            } else {
                              _showAddHabit(context, appState);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _isSelectionMode ? Icons.close_rounded : Icons.add_rounded,
                              color: Colors.white, size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildHabitStat(context, Icons.local_fire_department_rounded,
                        '${activeHabits.length}', 'Active', AppColors.warning),
                    const SizedBox(width: 12),
                    _buildHabitStat(context, Icons.check_circle_outline_rounded,
                        '$completedToday', 'Done Today', AppColors.success),
                    const SizedBox(width: 12),
                    _buildHabitStat(
                        context,
                        Icons.percent_rounded,
                        '${(completedToday / (activeHabits.isEmpty ? 1 : activeHabits.length) * 100).toStringAsFixed(0)}%',
                        'Rate',
                        AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab bar - glassmorphic
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppThemeColors.card(context),
                    border: Border.all(
                      color: AppThemeColors.border(context),
                      width: 1,
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppThemeColors.textTertiary(context),
                    labelStyle: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700),
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Daily (${dailyHabits.length})'),
                      Tab(text: 'Weekly (${weeklyHabits.length})'),
                      Tab(text: 'Monthly (${monthlyHabits.length})'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Habit list
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildHabitList(dailyHabits, appState),
                    _buildHabitList(weeklyHabits, appState),
                    _buildHabitList(monthlyHabits, appState),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHabitStat(
      BuildContext context, IconData icon, String value, String label, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppThemeColors.card(context),
          border: Border.all(
            color: AppThemeColors.border(context),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(value,
                softWrap: true,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(label,
                softWrap: true,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppThemeColors.textSecondary(context))),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildHabitList(List<HabitModel> habits, AppState appState) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppThemeColors.card(context),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.check_circle_outline_rounded,
                  size: 32, color: AppThemeColors.textSecondary(context)),
            ),
            const SizedBox(height: 12),
            Text('Your routine starts with one habit',
                softWrap: true,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context))),
            const SizedBox(height: 6),
            Text('Create your first habit to begin',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 14, color: AppThemeColors.textSecondary(context))),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    _showAddHabit(context, appState);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text('+ Add Habit',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppLayout.pagePadding,
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        final isSelected = _selectedHabitIds.contains(habit.id);
        final wasCompleted = habit.isCompletedToday;
        final isLast = index == habits.length - 1;
        return Column(
          children: [
            HabitCard(
                habit: habit,
                isSelected: isSelected,
                isSelectionMode: _isSelectionMode,
                onToggle: () {
                  HapticFeedback.lightImpact();
                  appState.toggleHabit(habit.id);
                  if (!wasCompleted) {
                    showXpOverlay(context, habit.xpReward);
                  }
                },
            onTap: () {
              if (_isSelectionMode) {
                _toggleHabitSelection(habit.id);
              }
            },
            onEdit: () => _showEditHabit(context, appState, habit),
            onLongPress: () {
              HapticFeedback.mediumImpact();
              if (!_isSelectionMode) {
                setState(() {
                  _isSelectionMode = true;
                  _selectedHabitIds.add(habit.id);
                });
              } else {
                _toggleHabitSelection(habit.id);
              }
            },
          )
              .animate()
              .fadeIn(delay: (index * 50).ms)
              .slideX(begin: 0.05),
          ],
        );
      },
    );
  }

  void _showCoinPopup(BuildContext context, int xp) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.monetization_on_rounded, color: AppColors.accent, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('+$xp XP earned!', softWrap: true, style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
          ],
        ),
        backgroundColor: AppThemeColors.card(context),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showAddHabit(BuildContext context, AppState appState) {
    Navigator.push(context, SlideUpRoute(page: const AddHabitSheet()));
  }

  void _showEditHabit(BuildContext context, AppState appState, HabitModel habit) {
    Navigator.push(context, SlideUpRoute(page: AddHabitSheet(editHabit: habit)));
  }
}


