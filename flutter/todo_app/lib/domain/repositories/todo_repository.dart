import 'package:todo_app/domain/entities/todo_entity.dart';

/// Contrat du repository Todo.
///
/// Définit toutes les opérations CRUD disponibles sur les todos.
abstract class TodoRepository {
  Future<List<TodoEntity>> getTodos();
  Future<TodoEntity> getTodoById(String todoId);
  Future<void> createTodo(TodoEntity todo);
  Future<void> updateTodo(TodoEntity todo);
  Future<void> deleteTodo(String todoId);
  Future<void> toggleTodoStatus(String todoId);
}