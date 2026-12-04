import 'package:todo_app/data/models/todo_model.dart';

/// Contrat de la source de données distante pour les Todos.
abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> getTodoById(String todoId);
  Future<TodoModel> createTodo(TodoModel todo);
  Future<TodoModel> updateTodo(String todoId, TodoModel todo);
  Future<void> deleteTodo(String todoId);
  Future<TodoModel> toggleTodoStatus(String todoId);
}