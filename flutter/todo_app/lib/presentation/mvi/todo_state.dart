import 'package:equatable/equatable.dart';
import 'package:todo_app/core/config/app_environment.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';

/// État immuable de la présentation Todo.
///
/// Le ViewModel émet cet état à chaque changement ; la View se reconstruit en conséquence.
class TodoState extends Equatable {
  final List<TodoEntity> todos;
  final bool isLoading;
  final String? errorMessage;
  final AppEnvironment environment;

  const TodoState({
    this.todos = const [],
    this.isLoading = false,
    this.errorMessage,
    required this.environment,
  });

  TodoState copyWith({
    List<TodoEntity>? todos,
    bool? isLoading,
    String? errorMessage,
    AppEnvironment? environment,
    bool clearError = false,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      environment: environment ?? this.environment,
    );
  }

  @override
  List<Object?> get props => [todos, isLoading, errorMessage, environment];
}
