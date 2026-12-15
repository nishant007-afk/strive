import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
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
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: AppThemeColors.text(context),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${pendingTasks.length} pending',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _showAddTask(appState),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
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
                    borderRadius: BorderRadius.circular(999),
                    color: AppThemeColors.card(context),
                    border: Border.all(
                      color: AppThemeColors.border(context),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppThemeColors.textTertiary(context),
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 13,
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
                              horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppThemeColors.card(context),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppThemeColors.border(context),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: isSelected
                                  ? Colors.white
                                  : AppThemeColors.textSecondary(context),
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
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
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.task_alt_rounded,
                  size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'No quests yet',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: AppThemeColors.text(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Start with one important thing',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppThemeColors.textTertiary(context),
              ),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    _showAddTask(appState);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.30),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text('+ New Quest',
                          style: GoogleFonts.poppins(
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
                  await showModalBottomSheet(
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

