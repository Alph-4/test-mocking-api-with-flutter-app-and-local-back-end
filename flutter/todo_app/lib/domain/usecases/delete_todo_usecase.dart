import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : supprimer un todo par son ID.
class DeleteTodoUseCase implements UseCase<void, String> {
  final TodoRepository repository;

  DeleteTodoUseCase(this.repository);

  @override
  Future<void> call(String todoId) async {
    return repository.deleteTodo(todoId);
  }
}