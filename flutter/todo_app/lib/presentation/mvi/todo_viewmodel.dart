import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod/riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/core/config/app_environment.dart';
import 'package:todo_app/core/config/app_config.dart';
import 'package:todo_app/core/usecase/usecase.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/domain/usecases/create_todo_usecase.dart';
import 'package:todo_app/domain/usecases/delete_todo_usecase.dart';
import 'package:todo_app/domain/usecases/get_todos_usecase.dart';
import 'package:todo_app/domain/usecases/toggle_todo_status_usecase.dart';
import 'package:todo_app/domain/usecases/update_todo_usecase.dart';
import 'package:todo_app/presentation/mvi/parent_mode_state.dart';
import 'package:todo_app/presentation/mvi/todo_intent.dart';
import 'package:todo_app/presentation/mvi/todo_state.dart';

/// ViewModel MVI pour la gestion des Todos.
///
/// Reçoit des [TodoIntent], appelle les UseCases correspondants,
/// et émet un nouvel [TodoState].
@Riverpod(keepAlive: true)
class TodoViewModel extends StateNotifier<TodoState> {
  final GetTodosUseCase _getTodosUseCase;
  final CreateTodoUseCase _createTodoUseCase;
  final UpdateTodoUseCase _updateTodoUseCase;
  final DeleteTodoUseCase _deleteTodoUseCase;
  final ToggleTodoStatusUseCase _toggleTodoStatusUseCase;

  final _effectsController = StreamController<ParentModeEffect>.broadcast();

  Stream<ParentModeEffect> get effects => _effectsController.stream;

  TodoViewModel({
    required AppEnvironment environment,
    required GetTodosUseCase getTodosUseCase,
    required CreateTodoUseCase createTodoUseCase,
    required UpdateTodoUseCase updateTodoUseCase,
    required DeleteTodoUseCase deleteTodoUseCase,
    required ToggleTodoStatusUseCase toggleTodoStatusUseCase,
  }) : _getTodosUseCase = getTodosUseCase,
       _createTodoUseCase = createTodoUseCase,
       _updateTodoUseCase = updateTodoUseCase,
       _deleteTodoUseCase = deleteTodoUseCase,
       _toggleTodoStatusUseCase = toggleTodoStatusUseCase,
       super(
         const TodoState(
           todos: [],
           isLoading: false,
           errorMessage: null,
           environment: AppEnvironment.dev,
         ),
       );

  /// Traite un Intent MVI et met à jour l'état en conséquence.
  void sendIntent(TodoIntent intent) {
    debugPrint("Intent reçu: $intent");
    switch (intent) {
      case LoadTodosIntent():
        _loadTodos();
      case CreateTodoIntent(title: final title, description: final description):
        _createTodo(title, description);
      case UpdateTodoIntent(
        id: final id,
        title: final title,
        description: final description,
      ):
        _updateTodo(id, title, description);
      case DeleteTodoIntent(todoId: final todoId):
        _deleteTodo(todoId);
      case ToggleTodoIntent(todoId: final todoId):
        _toggleTodo(todoId);
    }
  }

  Future<void> _loadTodos() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final todos = await _getTodosUseCase.call(NoParams());
      state = state.copyWith(todos: todos, isLoading: false);
    } catch (e) {
      _effectsController.add(
        ShowErrorSnackBarEffect("Erreur lors du chargement des todos"),
      );
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> _createTodo(String title, String description) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final todo = TodoEntity(
        id: '',
        title: title,
        description: description,
        isDone: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      debugPrint('Creating todo: $todo');
      await _createTodoUseCase.call(todo);
      await _loadTodos(); // Recharge la liste après création
      _effectsController.add(const ShowSuccessSnackBarEffect('Todo créé'));
    } catch (e) {
      _effectsController.add(
        ShowErrorSnackBarEffect('Erreur lors de la création : $e'),
      );
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _updateTodo(String id, String title, String description) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final existing = state.todos.where((t) => t.id == id).firstOrNull;
      if (existing == null) {
        _effectsController.add(
          const ShowErrorSnackBarEffect('Todo introuvable'),
        );
        state = state.copyWith(isLoading: false);
        return;
      }
      final updated = existing.copyWith(
        title: title,
        description: description,
        updatedAt: DateTime.now(),
      );
      await _updateTodoUseCase.call(updated);
      await _loadTodos();
      _effectsController.add(const ShowSuccessSnackBarEffect('Todo modifié'));
    } catch (e) {
      _effectsController.add(
        ShowErrorSnackBarEffect('Erreur lors de la modification : $e'),
      );
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _deleteTodo(String todoId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _deleteTodoUseCase.call(todoId);
      await _loadTodos();
      _effectsController.add(const ShowSuccessSnackBarEffect('Todo supprimé'));
    } catch (e) {
      _effectsController.add(
        ShowErrorSnackBarEffect('Erreur lors de la suppression : $e'),
      );
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _toggleTodo(String todoId) async {
    final previousTodos = state.todos;

    try {
      debugPrint('Toggle todo: $todoId');
      state = state.copyWith(
        todos: previousTodos.map((todo) {
          if (todo.id == todoId) {
            return todo.copyWith(isDone: !todo.isDone);
          }
          return todo;
        }).toList(),
      );

      await _toggleTodoStatusUseCase.call(todoId);
      debugPrint('Todo toggled successfully: $todoId');
    } catch (e) {
      debugPrint('Erreur lors du toggle du todo: $e');
      state = state.copyWith(todos: previousTodos);
      _effectsController.add(
        const ShowErrorSnackBarEffect('Erreur lors du toggle du todo'),
      );
    }
  }

  /// Retourne l'URL de base courante (pour l'affichage dans l'UI).
  String get currentBaseUrl => AppConfig.baseUrl(state.environment);
}
