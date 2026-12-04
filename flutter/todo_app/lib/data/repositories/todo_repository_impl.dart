import 'package:todo_app/data/models/todo_model.dart';
import 'package:todo_app/data/sources/todo_remote_data_source.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';
import 'package:todo_app/core/network/exceptions.dart';

/// Implémentation du repository Todo.
///
/// Adapte les modèles de données (TodoModel) vers les entités domaine (TodoEntity)
/// et gère les exceptions de la couche data.
class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;

  TodoRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<TodoEntity>> getTodos() async {
    try {
      final models = await remoteDataSource.getTodos();
      return models.map((model) => model.toEntity()).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors de la récupération des todos: $e');
    }
  }

  @override
  Future<TodoEntity> getTodoById(String todoId) async {
    try {
      final model = await remoteDataSource.getTodoById(todoId);
      return model.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors de la récupération du todo: $e');
    }
  }

  @override
  Future<void> createTodo(TodoEntity todo) async {
    try {
      final model = TodoModel.fromEntity(todo);
      await remoteDataSource.createTodo(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors de la création du todo: $e');
    }
  }

  @override
  Future<void> updateTodo(TodoEntity todo) async {
    try {
      final model = TodoModel.fromEntity(todo);
      await remoteDataSource.updateTodo(todo.id, model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors de la mise à jour du todo: $e');
    }
  }

  @override
  Future<void> deleteTodo(String todoId) async {
    try {
      await remoteDataSource.deleteTodo(todoId);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors de la suppression du todo: $e');
    }
  }

  @override
  Future<void> toggleTodoStatus(String todoId) async {
    try {
      await remoteDataSource.toggleTodoStatus(todoId);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Erreur lors du basculement du statut: $e');
    }
  }
}