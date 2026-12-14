import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../data/providers/app_state.dart';
import 'widgets/task_card.dart';
import 'proof_of_completion_sheet.dart';
import 'add_task_sheet.dart';
import '../../widgets/skeleton_loader.dart';
import '../../core/navigation/route_transitions.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/animated_overlay.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';
  String _selectedCategory = 'All';
  bool _isLoading = false;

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isLoading) return const ListSkeleton();
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final pendingTasks = appState.pendingTasks;
        final completedTasks = appState.completedTasks;
        final todayTasks = appState.todayTasks;

        return SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quests',
                      softWrap: true,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.text(context),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${pendingTasks.length} pending',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => _showAddTask(appState),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.add_rounded,
                                color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab bar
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
                    ),),child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppThemeColors.textTertiary(context),
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Today (${todayTasks.length})'),
                      Tab(text: 'Pending (${pendingTasks.length})'),
                      Tab(text: 'Done (${completedTasks.length})'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Category filter
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: ['All', ...AppConstants.categories].map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _selectedCategory = cat);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppThemeColors.card(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppThemeColors.border(context),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: isSelected
                                  ? Colors.white
                                  : AppThemeColors.textSecondary(context),
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Task list
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTaskList(
                        _filterTasks(todayTasks, _selectedCategory), appState),
                    _buildTaskList(
                        _filterTasks(pendingTasks, _selectedCategory), appState),
                    _buildTaskList(
                        _filterTasks(completedTasks, _selectedCategory), appState),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<TaskModel> _filterTasks(List<TaskModel> tasks, String category) {
    if (category == 'All') return tasks;
    return tasks.where((t) => t.category == category).toList();
  }

  Widget _buildTaskList(List<TaskModel> tasks, AppState appState) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppThemeColors.card(context),
                borderRadius: BorderRadius.circular(24),),child: Icon(Icons.task_alt_rounded,
                  size: 32, color: AppThemeColors.textSecondary(context)),
            ),
            const SizedBox(height: 12),
            Text(
              'No quests yet',
              softWrap: true,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Start with one important thing',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppThemeColors.textTertiary(context),
              ),
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    _showAddTask(appState);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text('+ New Quest',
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
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isLast = index == tasks.length - 1;
        return Column(
          children: [
            Slidable(
              key: Key(task.id),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => _showEditTask(appState, task),
                    backgroundColor: AppColors.info,
                    foregroundColor: Colors.white,
                    icon: Icons.edit_rounded,
                    label: 'Edit',
                    borderRadius: BorderRadius.circular(14),
                  ),
                  SlidableAction(
                    onPressed: (_) => _postponeTask(appState, task),
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    icon: Icons.schedule_rounded,
                    label: 'Postpone',
                    borderRadius: BorderRadius.circular(14),
                  ),
                  SlidableAction(
                    onPressed: (_) => _deleteTask(appState, task),
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    icon: Icons.delete_rounded,
                    label: 'Delete',
                    borderRadius: BorderRadius.circular(14),
                  ),
                ],
              ),
              child: TaskCard(
                task: task,
                onComplete: () async {
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ProofOfCompletionSheet(taskTitle: task.title),
                  );
                  appState.completeTask(task.id);
                  showXpOverlay(context, task.xpForTask);
                },
                onTap: () => _showEditTask(appState, task),
              ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05),
            ),
          ],
        );
      },
    );
  }

  void _showAddTask(AppState appState) {
    Navigator.push(context, SlideUpRoute(page: const AddTaskSheet()));
  }

  void _showEditTask(AppState appState, TaskModel task) {
    Navigator.push(context, SlideUpRoute(page: AddTaskSheet(editTask: task)));
  }

  void _postponeTask(AppState appState, TaskModel task) {
    final newDeadline = task.deadline?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1));
    appState.updateTask(task.copyWith(deadline: newDeadline));
    AnimatedOverlay.showInfo(context, 'Quest postponed');
  }

  void _deleteTask(AppState appState, TaskModel task) {
    appState.deleteTask(task.id);
    AnimatedOverlay.showError(context, 'Quest deleted');
  }
}

