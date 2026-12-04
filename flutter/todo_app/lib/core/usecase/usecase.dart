/// Classe de base pour tous les cas d'usage (UseCase).
///
/// Un UseCase encapsule une logique métier spécifique et est appelé
/// par le ViewModel (couche présentation).
abstract class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Représente l'absence de paramètre pour un UseCase.
class NoParams {}