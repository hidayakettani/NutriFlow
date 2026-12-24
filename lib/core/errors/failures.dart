/// Base class representing domain-level failures in NutriFlow.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

/// Failure returned when a local demo data source operation cannot complete.
class LocalDataFailure extends Failure {
  const LocalDataFailure(super.message);
}

/// Failure returned when user input does not satisfy validation constraints.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
