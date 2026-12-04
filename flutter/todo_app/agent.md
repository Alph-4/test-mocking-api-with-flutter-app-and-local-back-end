# Architecture Todo List — Flutter

## Vue d'ensemble

Cette application Todo List implémente **Clean Architecture** + **MVI** avec **Riverpod 2.x**.

## Arborescence

```
lib/
├── core/     # logique centrale
├── domain/   # entités + contrats
├── data/     # implémentation données
├── di/       # injection de dépendances
└── presentation/ # UI + MVI
```

## Couche par couche

- **Core** : `app_environment.dart`, `app_config.dart`, `dio_client.dart`, `usecase.dart`
- **Domain** : `TodoEntity` (Equatable), `TodoRepository` (interface), 6 UseCases
- **Data** : `TodoModel` (JSON), `TodoRemoteDataSource` + impl, `TodoRepositoryImpl`
- **DI** : `environmentProvider`, `dioClientProvider`, `todoRepositoryProvider`, `todoViewModelProvider`
- **Presentation** : `todo_intent.dart`, `todo_state.dart`, `todo_viewmodel.dart`, `todo_page.dart`, `todo_form_page.dart`, `todo_item.dart`, `environment_switch.dart`

## Pattern MVI

`Utilisateur action → Intent → ViewModel → Nouveau State → Vue reconstruit`

- **Intent** : `LoadTodosIntent`, `CreateTodoIntent`, `DeleteTodoIntent`, `ToggleTodoIntent`, `SwitchEnvironmentIntent`
- **State** : `TodoState` (todos, isLoading, errorMessage, environment) — immuable
- **ViewModel** : `StateNotifier<TodoState>` reçoit intents, appelle useCases, émet états, utilise `StreamController<ParentModeEffect>` pour SnackBars
- **Vue** : `ConsumerWidget` regarde l'état, écoute le stream pour SnackBars, affine l'UI

## Switch Dev/Prod

Enum `AppEnvironment` dans un `StateNotifier`. `dioClientProvider.family` recrée le client Dio automatiquement. UI : Switch + texte "LOCAL"/"DISTANT".

## Commandes utiles

`flutter pub get`, `flutter analyze`, `flutter build windows --debug`

## Notes

- Pas de `setState` manuel
- SnackBars via stream (`viewModel.effects.listen`)
- Hot reload OK
- API : Dev `http://localhost:3000/api/v1/todos`, Prod `https://...compute.instacloud-edge.com/api/v1/todos`
- Endpoints : `GET /todos`, `GET /todos/{id}`, `POST /todos/`, `PATCH /todos/{id}`, `DELETE /todos/{id}`, `PATCH /todos/toggle/status/{id}`