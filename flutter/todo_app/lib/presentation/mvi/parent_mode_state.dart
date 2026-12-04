sealed class ParentModeEffect {
  const ParentModeEffect();
}

final class ShowErrorSnackBarEffect extends ParentModeEffect {
  const ShowErrorSnackBarEffect(this.message);
  final String message;
}

final class ShowSuccessSnackBarEffect extends ParentModeEffect {
  const ShowSuccessSnackBarEffect(this.message);
  final String message;
}
