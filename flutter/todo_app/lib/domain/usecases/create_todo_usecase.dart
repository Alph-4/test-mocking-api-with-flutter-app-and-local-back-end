import 'package:flutter/material.dart';
import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Cas d'usage : créer un nouveau todo.
class CreateTodoUseCase implements UseCase<void, TodoEntity> {
  final TodoRepository repository;

  CreateTodoUseCase(this.repository);

  @override
  Future<void> call(TodoEntity todo) async {
    debugPrint(
      'CreateTodoUseCase: Creating todo with title "${todo.title}" and description "${todo.description}"',
    );
    return repository.createTodo(todo);
  }
}
