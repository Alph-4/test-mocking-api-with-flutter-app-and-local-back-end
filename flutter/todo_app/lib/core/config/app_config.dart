import 'app_environment.dart';

/// Configuration centralisée de l'application.
///
/// Définit les URLs de base des API selon l'environnement.
class AppConfig {
  AppConfig._();

  /// Retourne l'URL de base de l'API selon l'environnement.
  static String baseUrl(AppEnvironment environment) {
    switch (environment) {
      case AppEnvironment.dev:
        return 'http://localhost:3000/api/v1';
      case AppEnvironment.prod:
        return 'https://prod-main-api-704464-00tre1p1erm.compute.instacloud-edge.com/api/v1';
    }
  }
}