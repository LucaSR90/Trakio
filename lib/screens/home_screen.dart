import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/task.dart';
import '../providers/tasks_provider.dart';
import '../providers/loading_provider.dart';
import '../widgets/task_shimmer.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/section_label.dart';
import '../widgets/task_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listFilter = ref.watch(homeListFilterProvider);
    final tasksNotifier = ref.read(tasksProvider.notifier);
    final allTasks = ref.watch(tasksProvider);
    final isLoading = ref.watch(tasksLoadingProvider);
    final scheme = Theme.of(context).colorScheme;

    final pending = tasksNotifier.filtered(
      listFilter: listFilter,
      isCompleted: false,
    );
    final completed = tasksNotifier.filtered(
      listFilter: listFilter,
      isCompleted: true,
    );

    final isFullyEmpty = pending.isEmpty && completed.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Trakio',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          SearchAnchor(
            builder: (BuildContext context, SearchController controller) {
              return IconButton(
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  controller.openView();
                },
                tooltip: 'Buscar tareas',
              );
            },
            suggestionsBuilder:
                (BuildContext context, SearchController controller) {
              final query = controller.value.text.toLowerCase();
              return allTasks
                  .where((t) => t.title.toLowerCase().contains(query))
                  .map((task) => ListTile(
                        title: Text(task.title),
                        onTap: () {
                          controller.closeView(task.title);
                          context.push('/task/${task.id}');
                        },
                      ));
            },
          ),
          CircularIconButton(
            icon: Icons.notifications_rounded,
            onPressed: () {},
            backgroundColor: scheme.tertiary.withValues(alpha: 0.18),
            iconColor: scheme.tertiary,
            showDot: true,
            semanticsLabel: 'Notificaciones',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const FilterChipsRow(),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              color: scheme.primary,
              onRefresh: () async {
                ref.read(tasksLoadingProvider.notifier).state = true;
                await ref.read(tasksProvider.notifier).refreshTasks();
                await Future.delayed(const Duration(seconds: 1));
                ref.read(tasksLoadingProvider.notifier).state = false;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  if (isLoading)
                    ...List.generate(3, (index) => const TaskShimmer())
                  else if (isFullyEmpty)
                    EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'Sin tareas todavía',
                      message:
                          'Organiza tu día creando tu primera tarea o usa la captura por voz.',
                      actionLabel: 'Crear tarea',
                      onAction: () => context.go('/create'),
                    )
                  else ...[
                    SectionLabel(
                      left: 'Hoy',
                      right: '${pending.length} pendientes',
                    ),
                    if (pending.isEmpty)
                      EmptyState(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Nada pendiente por hoy',
                        message:
                            'Buen trabajo. Añade una tarea nueva cuando quieras.',
                        actionLabel: 'Nueva tarea',
                        onAction: () => context.go('/create'),
                      )
                    else
                      ...pending.map(
                        (task) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _DismissibleTask(
                            task: task,
                            child: TaskCard(
                              task: task,
                              onTap: () => context.push('/task/${task.id}'),
                              onToggleComplete: () {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(tasksProvider.notifier)
                                    .toggleCompleted(task.id);
                              },
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    SectionLabel(
                      left: 'Completadas',
                      right: '${completed.length}',
                    ),
                    if (completed.isEmpty)
                      const EmptyState(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'Aún no hay completadas',
                        message:
                            'Marca una tarea como hecha para verla en esta sección.',
                      )
                    else
                      ...completed.map(
                        (task) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _DismissibleTask(
                            task: task,
                            child: TaskCard(
                              task: task,
                              onTap: () => context.push('/task/${task.id}'),
                              onToggleComplete: () {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(tasksProvider.notifier)
                                    .toggleCompleted(task.id);
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DismissibleTask extends ConsumerWidget {
  const _DismissibleTask({
    required this.task,
    required this.child,
  });

  final Task task;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_sweep_rounded, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        HapticFeedback.mediumImpact();
        ref.read(tasksProvider.notifier).deleteTask(task.id);
        
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('«${task.title}» eliminada'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Deshacer',
              onPressed: () {
                ref.read(tasksProvider.notifier).addTask(task);
              },
            ),
          ),
        );
      },
      child: child,
    );
  }
}
