import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../models/task_priority.dart';
import '../providers/scan_draft_provider.dart';
import '../providers/tasks_provider.dart';
import '../widgets/task_card.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, this.taskId});

  final String? taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subtaskController = TextEditingController();

  TaskPriority _priority = TaskPriority.media;
  TaskCategory _category = TaskCategory.trabajo;
  DateTime _dueDate = DateTime.now().add(const Duration(hours: 2));

  bool get _isEditing => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadTask());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyPendingScanDraft());
    }
  }

  Future<void> _applyPendingScanDraft() async {
    final draft = ref.read(pendingScanDraftProvider) ??
        await ref.read(scanDraftStorageProvider).read();

    if (draft == null || !draft.isValid) return;

    setState(() {
      _titleController.text = draft.title;
      _descriptionController.text = draft.description;
    });

    ref.read(pendingScanDraftProvider.notifier).state = null;
    await ref.read(scanDraftStorageProvider).clear();
  }

  void _loadTask() {
    final task = ref.read(tasksProvider.notifier).getById(widget.taskId!);
    if (task == null) return;
    _titleController.text = task.title;
    _descriptionController.text = task.description;
    _priority = task.priority;
    _category = task.category;
    _dueDate = task.dueDate;
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _dueDate.hour,
          _dueDate.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(
          _dueDate.year,
          _dueDate.month,
          _dueDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El título es obligatorio')),
      );
      return;
    }

    HapticFeedback.lightImpact();

    final notifier = ref.read(tasksProvider.notifier);
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      final existing = notifier.getById(widget.taskId!);
      if (existing != null) {
        notifier.updateTask(
          existing.copyWith(
            title: title,
            description: description,
            category: _category,
            priority: _priority,
            dueDate: _dueDate,
          ),
        );
      }
    } else {
      notifier.addTask(
        Task(
          id: const Uuid().v4(),
          title: title,
          description: description,
          category: _category,
          priority: _priority,
          dueDate: _dueDate,
        ),
      );
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMMM', 'es');
    final timeFmt = DateFormat('HH:mm');
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea'),
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: 'Escanear tarea',
              icon: const Icon(Icons.document_scanner_outlined),
              onPressed: () async {
                final imported = await context.push<bool>('/scan');
                if (imported == true && mounted) {
                  await _applyPendingScanDraft();
                }
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: _isEditing ? TaskCard.heroTagFor(widget.taskId!) : 'new-task',
              child: Material(
                color: Colors.transparent,
                child: TextField(
                  controller: _titleController,
                  autofocus: !_isEditing,
                  style: textTheme.headlineSmall,
                  decoration: const InputDecoration(
                    labelText: 'Título de la tarea',
                    hintText: '¿Qué hay que hacer?',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Agrega detalles adicionales...',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
            const SizedBox(height: 32),
            Text('Configuración', style: textTheme.titleMedium),
            const SizedBox(height: 16),
            _SectionCard(
              child: Column(
                children: [
                  _ListTileAction(
                    icon: Icons.calendar_today_outlined,
                    label: 'Fecha',
                    value: dateFmt.format(_dueDate),
                    onTap: _pickDate,
                  ),
                  const Divider(indent: 56),
                  _ListTileAction(
                    icon: Icons.access_time_rounded,
                    label: 'Hora',
                    value: timeFmt.format(_dueDate),
                    onTap: _pickTime,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Prioridad y Categoría', style: textTheme.titleMedium),
            const SizedBox(height: 16),
            _SectionCard(
              child: Column(
                children: [
                  _PrioritySelector(
                    selected: _priority,
                    onSelected: (p) => setState(() => _priority = p),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _CategorySelector(
                    selected: _category,
                    onSelected: (c) => setState(() => _category = c),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(_isEditing ? 'Actualizar Tarea' : 'Crear Tarea'),
              ),
            ),
            const SizedBox(height: 16),
            if (_isEditing)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(tasksProvider.notifier).deleteTask(widget.taskId!);
                    context.pop();
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                    side: BorderSide(color: scheme.error),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: child,
    );
  }
}

class _ListTileAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ListTileAction({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: scheme.primary),
      title: Text(label),
      trailing: Text(
        value,
        style: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  final TaskPriority selected;
  final Function(TaskPriority) onSelected;

  const _PrioritySelector({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: TaskPriority.values.map((p) {
          final isSelected = selected == p;
          final color = _getPriorityColor(p);
          return ChoiceChip(
            label: Text(p.label),
            selected: isSelected,
            onSelected: (_) => onSelected(p),
            selectedColor: color.withValues(alpha: 0.2),
            labelStyle: TextStyle(
              color: isSelected ? color : null,
              fontWeight: isSelected ? FontWeight.bold : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.alta: return Colors.red;
      case TaskPriority.media: return Colors.orange;
      case TaskPriority.baja: return Colors.green;
    }
  }
}

class _CategorySelector extends StatelessWidget {
  final TaskCategory selected;
  final Function(TaskCategory) onSelected;

  const _CategorySelector({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.category_outlined),
      title: const Text('Categoría'),
      trailing: DropdownButton<TaskCategory>(
        value: selected,
        underline: const SizedBox(),
        onChanged: (v) => v != null ? onSelected(v) : null,
        items: TaskCategory.values.map((c) {
          return DropdownMenuItem(
            value: c,
            child: Text(c.label),
          );
        }).toList(),
      ),
    );
  }
}
