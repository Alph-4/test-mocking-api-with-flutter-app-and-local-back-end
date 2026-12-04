import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : basculer le statut isDone d'un todo.
class ToggleTodoStatusUseCase implements UseCase<void, String> {
  final TodoRepository repository;

  ToggleTodoStatusUseCase(this.repository);

  @override
  Future<void> call(String todoId) async {
    if (todoId.trim().isEmpty) {
      throw ArgumentError.value(todoId, 'todoId', 'Todo ID must not be empty');
    }
    return repository.toggleTodoStatus(todoId);
  }
}
