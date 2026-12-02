import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

class NetworkFailure extends Failure {
  const NetworkFailure();
}

class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure();
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure();
}

class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

class InvalidStateFailure extends Failure {
  const InvalidStateFailure();
}

class ConflictFailure extends Failure {
  const ConflictFailure();
}

class ValidationFailure extends Failure {
  const ValidationFailure({this.fieldErrors = const {}});

  final Map<String, List<String>> fieldErrors;

  @override
  List<Object?> get props => [fieldErrors];
}

class PaymentDeclinedFailure extends Failure {
  const PaymentDeclinedFailure();
}

class IdempotencyMismatchFailure extends Failure {
  const IdempotencyMismatchFailure();
}

class RateLimitedFailure extends Failure {
  const RateLimitedFailure();
}

class ServerFailure extends Failure {
  const ServerFailure();
}

class UnknownFailure extends Failure {
  const UnknownFailure();
}
