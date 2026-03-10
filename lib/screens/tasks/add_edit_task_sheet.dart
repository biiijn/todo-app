// lib/screens/tasks/add_edit_task_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/todo_model.dart';
import '../../widgets/custom_text_field.dart';

class AddEditTaskSheet extends StatefulWidget {
  final TodoItem? existingTask;
  const AddEditTaskSheet({super.key, this.existingTask});

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedPriority;

  bool get isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingTask?.title ?? '');
    _descController =
        TextEditingController(text: widget.existingTask?.description ?? '');
    _selectedPriority = widget.existingTask?.priority ?? 'medium';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: isWide ? size.width * 0.2 : 0),
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 8,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A3A5A),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title row
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isEditing ? Icons.edit_rounded : Icons.add_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isEditing ? 'Edit Task' : 'New Task',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.textHint),
                      ),
                    ],
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 24),

                  // Title field
                  CustomTextField(
                    controller: _titleController,
                    label: 'Task Title',
                    hint: 'What needs to be done?',
                    prefixIcon: Icons.task_alt_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Task title is required';
                      }
                      return null;
                    },
                  ).animate().fadeIn(duration: 300.ms, delay: 80.ms),
                  const SizedBox(height: 16),

                  // Description field
                  CustomTextField(
                    controller: _descController,
                    label: 'Description (optional)',
                    hint: 'Add more details...',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                  ).animate().fadeIn(duration: 300.ms, delay: 120.ms),
                  const SizedBox(height: 20),

                  // Priority selector
                  Text(
                    'Priority',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ).animate().fadeIn(duration: 300.ms, delay: 160.ms),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _PriorityOption(
                        label: 'Low',
                        color: AppColors.priorityLow,
                        icon: Icons.arrow_downward_rounded,
                        isSelected: _selectedPriority == 'low',
                        onTap: () => setState(() => _selectedPriority = 'low'),
                      ),
                      const SizedBox(width: 10),
                      _PriorityOption(
                        label: 'Medium',
                        color: AppColors.priorityMedium,
                        icon: Icons.remove_rounded,
                        isSelected: _selectedPriority == 'medium',
                        onTap: () =>
                            setState(() => _selectedPriority = 'medium'),
                      ),
                      const SizedBox(width: 10),
                      _PriorityOption(
                        label: 'High',
                        color: AppColors.priorityHigh,
                        icon: Icons.arrow_upward_rounded,
                        isSelected: _selectedPriority == 'high',
                        onTap: () => setState(() => _selectedPriority = 'high'),
                      ),
                    ],
                  ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                  const SizedBox(height: 24),

                  // Save button
                  Obx(() => SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: taskController.isSubmitting.value
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    if (isEditing) {
                                      taskController.updateTask(
                                        widget.existingTask!.copyWith(
                                          title: _titleController.text,
                                          description: _descController.text,
                                          priority: _selectedPriority,
                                        ),
                                      );
                                    } else {
                                      taskController.addTask(
                                        title: _titleController.text,
                                        description: _descController.text,
                                        priority: _selectedPriority,
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor:
                                AppColors.primary.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          child: taskController.isSubmitting.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Text(
                                  isEditing ? 'Update Task' : 'Add Task',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700),
                                ),
                        ),
                      )).animate().fadeIn(duration: 300.ms, delay: 240.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityOption extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriorityOption({
    required this.label,
    required this.color,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color:
                isSelected ? color.withValues(alpha: 0.2) : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : const Color(0xFF2A2A4A),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: isSelected ? color : AppColors.textHint, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
