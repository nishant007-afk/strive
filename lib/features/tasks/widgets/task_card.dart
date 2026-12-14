import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../data/models/task_model.dart';

class TaskCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onComplete;
  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onComplete,
    this.onTap,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: false);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = AppColors.getCategoryColor(widget.task.category);
    final priorityColor = AppColors.getPriorityColor(widget.task.priority);
    final isOverdue = widget.task.isOverdue;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.task.isCompleted
              ? AppColors.mintEmerald.withValues(alpha: 0.08)
              : isOverdue
                  ? AppColors.danger.withValues(alpha: 0.08)
                  : AppThemeColors.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.task.isCompleted
                ? AppColors.mintEmerald.withValues(alpha: 0.3)
                : isOverdue
                    ? AppColors.danger.withValues(alpha: 0.3)
                    : AppThemeColors.border(context),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: widget.task.isCompleted
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      widget.onComplete();
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: widget.task.isCompleted
                      ? AppColors.mintEmerald
                      : AppThemeColors.surface(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.task.isCompleted
                        ? AppColors.mintEmerald
                        : isOverdue
                            ? AppColors.danger.withValues(alpha: 0.4)
                            : AppThemeColors.border(context),
                    width: 1.5,
                  ),
                ),
                child: widget.task.isCompleted
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.task.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: widget.task.isCompleted
                          ? AppThemeColors.textSecondary(context)
                          : AppThemeColors.text(context),
                      decoration: widget.task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.task.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.task.description,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppThemeColors.textTertiary(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: priorityColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.task.priority,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: categoryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.task.category,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (widget.task.deadline != null) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: isOverdue
                                ? AppColors.danger.withValues(alpha: 0.15)
                                : AppThemeColors.surface(context),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isOverdue
                                  ? AppColors.danger.withValues(alpha: 0.3)
                                  : AppThemeColors.border(context),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: isOverdue
                                    ? AppColors.danger
                                    : AppThemeColors.textSecondary(context),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatDeadline(widget.task.deadline!),
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: isOverdue
                                      ? AppColors.danger
                                      : AppThemeColors.textSecondary(
                                          context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${widget.task.xpForTask} XP',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDeadline(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);

    if (diff.isNegative) return 'Overdue';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }
}
