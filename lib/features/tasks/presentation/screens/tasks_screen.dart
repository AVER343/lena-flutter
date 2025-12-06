import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/tasks_provider.dart';
import '../../domain/entities/task.dart';
import 'package:flutter_lena/core/widgets/app_card.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    final filter = ref.watch(tasksFilterProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: tasksAsync.when(
        data: (tasks) {
          final filteredTasks = _filterTasks(tasks, filter);

          if (filteredTasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tasks in ${filter.name}',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return _TaskItem(task: task);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskDialog(context),
        backgroundColor: const Color(0xFF10B981),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  List<Task> _filterTasks(List<Task> tasks, TaskFilterType filter) {
    switch (filter) {
      case TaskFilterType.inbox:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilterType.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilterType.today:
        final now = DateTime.now();
        return tasks
            .where((t) => t.dueDate != null && _isSameDay(t.dueDate!, now))
            .toList();
      case TaskFilterType.suggestions:
        // Placeholder for suggestions logic
        return [];
      default:
        return tasks;
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _showCreateTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _CreateTaskDialog(),
    );
  }
}

class _TaskItem extends ConsumerWidget {
  final Task task;
  const _TaskItem({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        hasBorder: true,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Transform.scale(
            scale: 1.1,
            child: Checkbox(
              value: task.isCompleted,
              activeColor: const Color(0xFF10B981),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: BorderSide(color: Colors.grey[600]!, width: 2),
              onChanged: (_) {
                ref.read(tasksProvider.notifier).toggleComplete(task);
              },
            ),
          ),
          title: Text(
            task.title,
            style: GoogleFonts.outfit(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              decorationColor: Colors.grey,
              color: task.isCompleted ? Colors.grey : Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: task.description != null && task.description!.isNotEmpty
              ? Text(
                  task.description!,
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                )
              : null,
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.grey[600], size: 20),
            onPressed: () {
              ref.read(tasksProvider.notifier).deleteTask(task.id);
            },
          ),
        ),
      ),
    );
  }
}

class _CreateTaskDialog extends ConsumerStatefulWidget {
  const _CreateTaskDialog();
  @override
  ConsumerState<_CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<_CreateTaskDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF16181D),
      title: const Text('New Task', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'What needs to be done?',
          hintStyle: TextStyle(color: Colors.grey[600]),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[800]!),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF10B981)),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[500])),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text(
            'Create',
            style: TextStyle(color: Color(0xFF10B981)),
          ),
        ),
      ],
    );
  }

  void _submit() {
    if (_controller.text.isNotEmpty) {
      ref.read(tasksProvider.notifier).createTask(_controller.text);
      Navigator.pop(context);
    }
  }
}
