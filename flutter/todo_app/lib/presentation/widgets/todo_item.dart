import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/di/injection_container.dart';
import 'package:todo_app/presentation/mvi/todo_intent.dart';
import 'package:todo_app/presentation/view/todo_form_page.dart';

/// Widget affichant un seul todo dans la liste.
class TodoItem extends ConsumerWidget {
  final TodoEntity todo;

  const TodoItem({super.key, required this.todo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(todoViewModelProvider.notifier);

    return Dismissible(
      key: Key(todo.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        viewModel.sendIntent(DeleteTodoIntent(todoId: todo.id));
      },
      child: ListTile(
        leading: Checkbox(
          value: todo.isDone,
          onChanged: (_) {
            viewModel.sendIntent(ToggleTodoIntent(todoId: todo.id));
          },
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isDone ? TextDecoration.lineThrough : null,
            color: todo.isDone ? Colors.grey : null,
          ),
        ),
        subtitle: todo.description.isNotEmpty
            ? Text(
                todo.description,
                style: TextStyle(
                  decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  color: todo.isDone ? Colors.grey : null,
                ),
              )
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.blue),
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => TodoFormPage(todo: todo)));
          },
        ),
      ),
    );
  }
}
