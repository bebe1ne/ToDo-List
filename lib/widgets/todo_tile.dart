import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../providers/todo_list_provider.dart';

class TodoTile extends ConsumerWidget {
  const TodoTile({super.key, required this.todo});

  final TodoItem todo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hasDescription =
        todo.description != null && todo.description!.isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) =>
              ref.read(todoListProvider.notifier).toggleTodo(todo.id),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
        subtitle: hasDescription
            ? Text(
                todo.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: () => context.push('/todos/${todo.id}'),
      ),
    );
  }
}
