/// Exception de base pour les erreurs de l'application.
class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

/// Erreur retournée par le serveur (HTTP 4xx/5xx).
class ServerException extends AppException {
  ServerException(super.message);
}

/// Erreur de connexion (pas d'internet, serveur indisponible, etc.).
class NoInternetException extends AppException {
  NoInternetException(super.message);
}