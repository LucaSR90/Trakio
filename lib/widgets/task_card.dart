import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_priority.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;

  static String heroTagFor(String taskId) => 'task-title-$taskId';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final showPriority = task.priority == TaskPriority.alta;

    return Card(
      elevation: 0,
      color: task.isCompleted
          ? scheme.surfaceContainerLow
          : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: task.isCompleted
              ? scheme.outlineVariant.withValues(alpha: 0.5)
              : scheme.outline.withValues(alpha: 0.1),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: task.isCompleted
                    ? 'Marcar «${task.title}» como pendiente'
                    : 'Marcar «${task.title}» como completada',
                child: IconButton(
                  onPressed: onToggleComplete,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      task.isCompleted
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      key: ValueKey(task.isCompleted),
                      color: task.isCompleted ? scheme.primary : scheme.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: heroTagFor(task.id),
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          task.title,
                          style: textTheme.titleMedium?.copyWith(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.isCompleted
                                ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (!task.isCompleted) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _TaskTag(
                            label: task.category.label,
                            icon: Icons.label_outline,
                          ),
                          if (showPriority)
                            const _TaskTag(
                              label: "Prioridad Alta",
                              icon: Icons.priority_high,
                              isPrimary: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskTag extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;

  const _TaskTag({
    required this.label,
    required this.icon,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPrimary ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isPrimary ? scheme.onErrorContainer : scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: isPrimary ? scheme.onErrorContainer : scheme.onSecondaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
