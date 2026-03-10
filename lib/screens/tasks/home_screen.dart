import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/task_card.dart';
import 'add_edit_task_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<TaskController>().fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    final AuthController authController = Get.find<AuthController>();
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final isDesktop = size.width > 900;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: isDesktop
              ? _DesktopLayout(
                  taskController: taskController,
                  authController: authController,
                )
              : _MobileLayout(
                  taskController: taskController,
                  authController: authController,
                  isTablet: isTablet,
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Add Task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
        elevation: 8,
      )
          .animate()
          .scale(duration: 400.ms, delay: 500.ms, curve: Curves.elasticOut),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddEditTaskSheet(),
    );
  }
}

// ═══════════════════════════════════════════
// Mobile/Tablet Layout
// ═══════════════════════════════════════════

class _MobileLayout extends StatelessWidget {
  final TaskController taskController;
  final AuthController authController;
  final bool isTablet;

  const _MobileLayout({
    required this.taskController,
    required this.authController,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // App Bar
        SliverToBoxAdapter(
          child: _AppHeader(authController: authController, isCompact: false),
        ),

        // Stats Row
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _StatsRow(taskController: taskController),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 20)),

        // Filter chips
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _FilterChips(taskController: taskController),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // Task list
        Obx(() {
          if (taskController.isLoading.value) {
            return const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            );
          }

          final tasks = taskController.filteredTasks;
          if (tasks.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                filter: taskController.currentFilter.value.name,
              ),
            );
          }

          return SliverPadding(
            padding: EdgeInsets.fromLTRB(
                isTablet ? 40 : 20, 0, isTablet ? 40 : 20, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return TaskCard(task: tasks[index], index: index);
                },
                childCount: tasks.length,
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ═══════════════════════════════════════════
// Desktop Layout
// ═══════════════════════════════════════════

class _DesktopLayout extends StatelessWidget {
  final TaskController taskController;
  final AuthController authController;

  const _DesktopLayout({
    required this.taskController,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 280,
          decoration: const BoxDecoration(
            color: AppColors.bgCard,
            border: Border(right: BorderSide(color: Color(0xFF2A2A4A))),
          ),
          child: Column(
            children: [
              const SizedBox(height: 28),
              // Logo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'TaskFlow',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                                letterSpacing: -0.5,
                              ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Divider(color: Color(0xFF2A2A4A), height: 1),
              const SizedBox(height: 24),

              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _SidebarStats(taskController: taskController),
              ),
              const SizedBox(height: 24),
              const Divider(color: Color(0xFF2A2A4A), height: 1),
              const SizedBox(height: 24),

              // Filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _SidebarFilters(taskController: taskController),
              ),

              const Spacer(),
              const Divider(color: Color(0xFF2A2A4A), height: 1),
              // User info
              _UserTile(authController: authController),
            ],
          ),
        ),

        // Main content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
                child: Row(
                  children: [
                    Obx(() => Text(
                          _getFilterTitle(taskController.currentFilter.value),
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(fontSize: 26),
                        )),
                    const Spacer(),
                    Obx(() => Text(
                          '${taskController.filteredTasks.length} tasks',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Obx(() {
                  if (taskController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    );
                  }
                  final tasks = taskController.filteredTasks;
                  if (tasks.isEmpty) {
                    return EmptyStateWidget(
                        filter: taskController.currentFilter.value.name);
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 100),
                    physics: const BouncingScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) =>
                        TaskCard(task: tasks[index], index: index),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getFilterTitle(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return 'Active Tasks';
      case TaskFilter.completed:
        return 'Completed';
      default:
        return 'All Tasks';
    }
  }
}

// ═══════════════════════════════════════════
// Shared Sub-Widgets
// ═══════════════════════════════════════════

class _AppHeader extends StatelessWidget {
  final AuthController authController;
  final bool isCompact;

  const _AppHeader({required this.authController, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      'Hello, ${authController.userDisplayName} 👋',
                      style: Theme.of(context).textTheme.headlineMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                const SizedBox(height: 4),
                Text(
                  "Let's get things done today!",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // User avatar + logout
          GestureDetector(
            onTap: () => _showLogoutDialog(context, authController),
            child: Obx(() {
              final photoUrl = authController.userPhotoUrl;
              return Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5), width: 2),
                ),
                child: photoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(photoUrl, fit: BoxFit.cover),
                      )
                    : Center(
                        child: Text(
                          authController.userInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
              );
            }),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  void _showLogoutDialog(BuildContext context, AuthController authController) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              authController.logout();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.priorityHigh),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final TaskController taskController;
  const _StatsRow({required this.taskController});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          children: [
            _StatCard(
              label: 'Total',
              value: taskController.totalCount,
              color: AppColors.primary,
              icon: Icons.list_alt_rounded,
            ),
            const SizedBox(width: 10),
            _StatCard(
              label: 'Active',
              value: taskController.activeCount,
              color: AppColors.accentOrange,
              icon: Icons.pending_actions_rounded,
            ),
            const SizedBox(width: 10),
            _StatCard(
              label: 'Done',
              value: taskController.completedCount,
              color: AppColors.accentGreen,
              icon: Icons.task_alt_rounded,
            ),
          ],
        )).animate().fadeIn(duration: 400.ms, delay: 150.ms);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w800, fontSize: 22),
            ),
            Text(
              label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final TaskController taskController;
  const _FilterChips({required this.taskController});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          children: TaskFilter.values.map((filter) {
            final isSelected = taskController.currentFilter.value == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: isSelected,
                label: Text(_filterLabel(filter)),
                onSelected: (_) => taskController.setFilter(filter),
                showCheckmark: false,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color:
                      isSelected ? AppColors.primary : const Color(0xFF2A2A4A),
                ),
              ),
            );
          }).toList(),
        )).animate().fadeIn(duration: 400.ms, delay: 200.ms);
  }

  String _filterLabel(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return 'Active';
      case TaskFilter.completed:
        return 'Completed';
      default:
        return 'All';
    }
  }
}

class _SidebarStats extends StatelessWidget {
  final TaskController taskController;
  const _SidebarStats({required this.taskController});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = taskController.totalCount;
      final done = taskController.completedCount;
      final progress = total == 0 ? 0.0 : done / total;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '$done/$total',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.bgSurface,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${taskController.activeCount} tasks remaining',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      );
    });
  }
}

class _SidebarFilters extends StatelessWidget {
  final TaskController taskController;
  const _SidebarFilters({required this.taskController});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
          children: TaskFilter.values.map((filter) {
            final isSelected = taskController.currentFilter.value == filter;
            return Container(
              margin: const EdgeInsets.only(bottom: 4),
              child: ListTile(
                leading: Icon(
                  _icon(filter),
                  color: isSelected ? AppColors.primary : AppColors.textHint,
                  size: 20,
                ),
                title: Text(
                  _label(filter),
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                selected: isSelected,
                selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                dense: true,
                onTap: () => taskController.setFilter(filter),
              ),
            );
          }).toList(),
        ));
  }

  IconData _icon(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return Icons.pending_actions_rounded;
      case TaskFilter.completed:
        return Icons.task_alt_rounded;
      default:
        return Icons.list_alt_rounded;
    }
  }

  String _label(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return 'Active';
      case TaskFilter.completed:
        return 'Completed';
      default:
        return 'All Tasks';
    }
  }
}

class _UserTile extends StatelessWidget {
  final AuthController authController;
  const _UserTile({required this.authController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Obx(() {
            final photoUrl = authController.userPhotoUrl;
            return Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: photoUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(photoUrl, fit: BoxFit.cover),
                    )
                  : Center(
                      child: Text(
                        authController.userInitials,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14),
                      ),
                    ),
            );
          }),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authController.userDisplayName,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      authController.userEmail,
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )),
          ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: () => authController.logout(),
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.textHint, size: 18),
          ),
        ],
      ),
    );
  }
}
