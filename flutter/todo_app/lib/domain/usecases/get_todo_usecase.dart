import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : récupérer un todo par son ID.
class GetTodoUseCase implements UseCase<TodoEntity, String> {
  final TodoRepository repository;

  GetTodoUseCase(this.repository);

  @override
  Future<TodoEntity> call(String todoId) async {
    return repository.getTodoById(todoId);
  }
}