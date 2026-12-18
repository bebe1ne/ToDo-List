import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../providers/todo_list_provider.dart';

class TodoDetailsScreen extends ConsumerWidget {
  const TodoDetailsScreen({super.key, required this.todoId});

  final String todoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todoListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: todosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text('Could not load task.')),
              data: (todos) {
                TodoItem? found;
                for (final item in todos) {
                  if (item.id == todoId) {
                    found = item;
                    break;
                  }
                }
                if (found == null) {
                  return const Center(child: Text('Task not found.'));
                }
                final task = found;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Chip(
                            label: Text(
                              task.isCompleted ? 'Completed' : 'Pending',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (task.description == null || task.description!.isEmpty)
                            ? 'No description provided.'
                            : task.description!,
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => ref
                                .read(todoListProvider.notifier)
                                .toggleTodo(task.id),
                            icon: Icon(
                              task.isCompleted ? Icons.undo : Icons.check,
                            ),
                            label: Text(
                              task.isCompleted
                                  ? 'Mark as not done'
                                  : 'Mark as done',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.push(
                              '/todos/${task.id}/edit',
                              extra: task,
                            ),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
