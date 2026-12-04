import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : mettre à jour un todo existant.
class UpdateTodoUseCase implements UseCase<void, TodoEntity> {
  final TodoRepository repository;

  UpdateTodoUseCase(this.repository);

  @override
  Future<void> call(TodoEntity todo) async {
    return repository.updateTodo(todo);
  }
}