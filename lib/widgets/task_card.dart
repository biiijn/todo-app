// lib/widgets/task_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/task_controller.dart';
import '../core/theme/app_colors.dart';
import '../models/todo_model.dart';
import '../screens/tasks/add_edit_task_sheet.dart';
import 'priority_badge.dart';

class TaskCard extends StatelessWidget {
  final TodoItem task;
  final int index;

  const TaskCard({super.key, required this.task, required this.index});

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.priorityHigh.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.priorityHigh.withValues(alpha: 0.4), width: 1),
        ),
        alignment: Alignment.centerRight,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_rounded, color: AppColors.priorityHigh, size: 26),
            SizedBox(height: 4),
            Text(
              'Delete',
              style: TextStyle(
                  color: AppColors.priorityHigh,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: AppColors.bgCard,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Delete Task',
                style: TextStyle(color: AppColors.textPrimary)),
            content: Text(
              'Are you sure you want to delete "${task.title}"?',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.priorityHigh),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => taskController.deleteTask(task.id),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          gradient: task.isCompleted
              ? null
              : const LinearGradient(
                  colors: [AppColors.bgCard, AppColors.bgSurface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: task.isCompleted ? AppColors.bgCard.withValues(alpha: 0.5) : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isCompleted
                ? const Color(0xFF2A2A4A).withValues(alpha: 0.5)
                : _borderColor(task.priority),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _showEditSheet(context, task),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkbox
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: Checkbox(
                        value: task.isCompleted,
                        onChanged: (_) => taskController.toggleComplete(task),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: task.isCompleted
                                          ? AppColors.textHint
                                          : AppColors.textPrimary,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      decorationColor: AppColors.textHint,
                                    ),
                              ),
                            ),
                            PriorityBadge(
                                priority: task.priority, compact: true),
                          ],
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: task.isCompleted
                                      ? AppColors.textHint
                                      : AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.schedule_rounded,
                                size: 12, color: AppColors.textHint),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, y').format(task.createdAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(fontSize: 11),
                            ),
                            const Spacer(),
                            // Edit button
                            GestureDetector(
                              onTap: () => _showEditSheet(context, task),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSurfaceLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.edit_rounded,
                                    size: 14, color: AppColors.primary),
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
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 350.ms, delay: (index * 60).ms)
        .slideX(begin: 0.08, duration: 350.ms, delay: (index * 60).ms);
  }

  Color _borderColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.priorityHigh.withValues(alpha: 0.35);
      case 'low':
        return AppColors.priorityLow.withValues(alpha: 0.35);
      default:
        return const Color(0xFF2A2A4A);
    }
  }

  void _showEditSheet(BuildContext context, TodoItem task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTaskSheet(existingTask: task),
    );
  }
}
