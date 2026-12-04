/// Intent MVI représentant une action utilisateur.
///
/// Le ViewModel reçoit ces intents et les traite en appelant les UseCases,
/// puis émet un nouvel État.
sealed class TodoIntent {
  const TodoIntent();
}

/// Charger la liste de tous les todos.
class LoadTodosIntent extends TodoIntent {
  const LoadTodosIntent();
}

/// Créer un nouveau todo.
class CreateTodoIntent extends TodoIntent {
  final String title;
  final String description;

  const CreateTodoIntent({required this.title, required this.description});
}

/// Mettre à jour un todo existant.
class UpdateTodoIntent extends TodoIntent {
  final String id;
  final String title;
  final String description;

  const UpdateTodoIntent({
    required this.id,
    required this.title,
    required this.description,
  });
}

/// Supprimer un todo par son ID.
class DeleteTodoIntent extends TodoIntent {
  final String todoId;

  const DeleteTodoIntent({required this.todoId});
}

/// Basculer le statut isDone d'un todo.
class ToggleTodoIntent extends TodoIntent {
  final String todoId;

  const ToggleTodoIntent({required this.todoId});
}
