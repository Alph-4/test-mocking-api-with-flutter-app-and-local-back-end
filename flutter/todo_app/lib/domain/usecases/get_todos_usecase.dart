import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : récupérer la liste de tous les todos.
class GetTodosUseCase implements UseCase<List<TodoEntity>, NoParams> {
  final TodoRepository repository;

  GetTodosUseCase(this.repository);

  @override
  Future<List<TodoEntity>> call(NoParams params) async {
    return repository.getTodos();
  }
}