import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/core/config/app_environment.dart';
import 'package:todo_app/core/network/dio_client.dart';
import 'package:todo_app/data/repositories/todo_repository_impl.dart';
import 'package:todo_app/data/sources/todo_remote_data_source_impl.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';
import 'package:todo_app/domain/usecases/create_todo_usecase.dart';
import 'package:todo_app/domain/usecases/delete_todo_usecase.dart';
import 'package:todo_app/domain/usecases/get_todos_usecase.dart';
import 'package:todo_app/domain/usecases/toggle_todo_status_usecase.dart';
import 'package:todo_app/domain/usecases/update_todo_usecase.dart';
import 'package:todo_app/presentation/mvi/todo_state.dart';
import 'package:todo_app/presentation/mvi/todo_viewmodel.dart';

/// Provider de l'environnement courant (Dev / Prod).
///
/// Le switch d'environnement se fait en modifiant l'état de ce notifier.
/// Tous les providers qui en dépendent se rechargent automatiquement.
final environmentProvider =
    StateNotifierProvider<EnvironmentNotifier, AppEnvironment>((ref) {
      return EnvironmentNotifier();
    });

class EnvironmentNotifier extends StateNotifier<AppEnvironment> {
  EnvironmentNotifier() : super(AppEnvironment.dev);

  void switchEnvironment() {
    state = state == AppEnvironment.dev
        ? AppEnvironment.prod
        : AppEnvironment.dev;
  }

  void setEnvironment(AppEnvironment environment) {
    state = environment;
  }
}

/// Provider du client Dio, recréé quand l'environnement change.
final dioClientProvider = Provider.family<Dio, AppEnvironment>((
  ref,
  environment,
) {
  return DioClient.create(environment);
});

/// Provider du repository Todo, dépendant de l'environnement via Dio.
final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final environment = ref.watch(environmentProvider);
  final dio = ref.watch(dioClientProvider(environment));
  final dataSource = TodoRemoteDataSourceImpl(dio);
  return TodoRepositoryImpl(dataSource);
});

/// Providers des cas d'usage (dépendent du repository).
final getTodosUseCaseProvider = Provider<GetTodosUseCase>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return GetTodosUseCase(repository);
});

final createTodoUseCaseProvider = Provider<CreateTodoUseCase>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return CreateTodoUseCase(repository);
});

final updateTodoUseCaseProvider = Provider<UpdateTodoUseCase>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return UpdateTodoUseCase(repository);
});

final deleteTodoUseCaseProvider = Provider<DeleteTodoUseCase>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return DeleteTodoUseCase(repository);
});

final toggleTodoStatusUseCaseProvider = Provider<ToggleTodoStatusUseCase>((
  ref,
) {
  final repository = ref.watch(todoRepositoryProvider);
  return ToggleTodoStatusUseCase(repository);
});

/// Provider du ViewModel MVI Todo.
final todoViewModelProvider = StateNotifierProvider<TodoViewModel, TodoState>((
  ref,
) {
  final environment = ref.watch(environmentProvider);

  return TodoViewModel(
    environment: environment,
    getTodosUseCase: ref.watch(getTodosUseCaseProvider),
    createTodoUseCase: ref.watch(createTodoUseCaseProvider),
    updateTodoUseCase: ref.watch(updateTodoUseCaseProvider),
    deleteTodoUseCase: ref.watch(deleteTodoUseCaseProvider),
    toggleTodoStatusUseCase: ref.watch(toggleTodoStatusUseCaseProvider),
  );
});
