// lib/widgets/empty_state_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';

class EmptyStateWidget extends StatelessWidget {
  final String filter;

  const EmptyStateWidget({super.key, required this.filter});

  String get _title {
    switch (filter) {
      case 'active':
        return 'No active tasks!';
      case 'completed':
        return 'No completed tasks yet';
      default:
        return 'No tasks yet!';
    }
  }

  String get _subtitle {
    switch (filter) {
      case 'active':
        return "You've completed everything. Great job! 🎉";
      case 'completed':
        return 'Complete a task and it will show up here.';
      default:
        return 'Tap the + button to add your first task and get started.';
    }
  }

  IconData get _icon {
    switch (filter) {
      case 'completed':
        return Icons.task_alt_rounded;
      default:
        return Icons.checklist_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: const Color(0xFF2A2A4A), width: 1.5),
              ),
              child: Icon(
                _icon,
                size: 56,
                color: AppColors.primary.withValues(alpha: 0.6),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(
                begin: 1.0,
                end: 1.05,
                duration: 2000.ms,
                curve: Curves.easeInOut),
            const SizedBox(height: 28),
            Text(
              _title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              _subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.1, duration: 500.ms),
      ),
    );
  }
}
