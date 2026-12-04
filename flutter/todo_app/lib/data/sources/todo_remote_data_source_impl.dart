import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:todo_app/data/models/todo_model.dart';
import 'package:todo_app/data/sources/todo_remote_data_source.dart';

/// Implémentation de la source distante utilisant Dio.
class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final Dio dio;

  TodoRemoteDataSourceImpl(this.dio);

  @override
  Future<List<TodoModel>> getTodos() async {
    final response = await dio.get<Object?>('/todos');

    final payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for /todos response, got ${payload.runtimeType}',
      );
    }

    if (payload['success'] == false) {
      throw StateError(
        payload['message']?.toString() ?? 'Failed to fetch todos',
      );
    }

    final rawList = payload['data'];
    if (rawList is! List) {
      throw FormatException(
        'Expected List under response.data["data"], got ${rawList.runtimeType}',
      );
    }

    final todos = rawList
        .whereType<Map<String, dynamic>>()
        .map(TodoModel.fromJson)
        .toList();

    return todos;
  }

  @override
  Future<TodoModel> getTodoById(String todoId) async {
    final response = await dio.get('/todos/$todoId');
    debugPrint(
      'Response data for todo $todoId: ${response.data}',
    ); // Ajout du log pour le débogage
    return TodoModel.fromJson(response.data);
  }

  @override
  Future<TodoModel> createTodo(TodoModel todo) async {
    final response = await dio.post<Object?>(
      '/todos/',
      data: <String, dynamic>{
        'title': todo.title.trim(),
        'description': todo.description.trim(),
      },
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for createTodo response, got ${body.runtimeType}',
      );
    }

    if (body['success'] == false) {
      throw StateError(body['message']?.toString() ?? 'Failed to create todo');
    }

    final todoJson = body['data'];
    if (todoJson is! Map<String, dynamic>) {
      throw FormatException(
        'Expected todo object under response.data["data"], got ${todoJson.runtimeType}',
      );
    }

    return TodoModel.fromJson(todoJson);
  }

  @override
  Future<TodoModel> updateTodo(String todoId, TodoModel todo) async {
    final response = await dio.patch('/todos/$todoId', data: todo.toJson());
    return TodoModel.fromJson(response.data);
  }

  @override
  Future<void> deleteTodo(String todoId) async {
    await dio.delete('/todos/$todoId');
  }

  @override
  Future<TodoModel> toggleTodoStatus(String todoId) async {
    final encodedId = Uri.encodeComponent(todoId);
    final response = await dio.patch<Object?>(
      '/todos/toggle/status/$encodedId',
    );

    final payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for toggle response, got ${payload.runtimeType}',
      );
    }

    if (payload['success'] == false) {
      throw StateError(
        payload['message']?.toString() ?? 'Failed to toggle todo status',
      );
    }

    final todoJson = payload['data'];
    if (todoJson is! Map<String, dynamic>) {
      throw FormatException(
        'Expected todo object under response.data["data"], got ${todoJson.runtimeType}',
      );
    }

    return TodoModel.fromJson(todoJson);
  }
}
