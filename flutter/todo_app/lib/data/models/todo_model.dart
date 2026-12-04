import 'package:todo_app/domain/entities/todo_entity.dart';

/// Modèle de données correspondant au format JSON de l'API.
///
/// Contient les champs spécifiques à l'API (_id, __v) et sait se convertir
/// vers/ depuis l'entité domaine TodoEntity.
class TodoModel {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final String createdAt;
  final String updatedAt;
  final int v;

  TodoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  /// Crée un TodoModel à partir d'une Map JSON.
  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      v: json['__v'] as int? ?? 0,
    );
  }

  /// Convertit le modèle en Map JSON pour l'envoi à l'API.
  Map<String, dynamic> toJson() {
    return {'title': title, 'description': description};
  }

  /// Convertit le modèle en entité domaine.
  TodoEntity toEntity() {
    return TodoEntity(
      id: id,
      title: title,
      description: description,
      isDone: isDone,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  /// Crée un TodoModel à partir d'une entité domaine (pour la création).
  factory TodoModel.fromEntity(TodoEntity entity) {
    return TodoModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isDone: entity.isDone,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      v: 0,
    );
  }
}
