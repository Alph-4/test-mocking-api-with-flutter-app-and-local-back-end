/// Environnement d'exécution de l'application.
///
/// Permet de basculer entre un backend local (dev) et l'API distante (prod)
/// sans redémarrer l'application.
enum AppEnvironment {
  dev,
  prod,
}