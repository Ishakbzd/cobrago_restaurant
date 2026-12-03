import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';

class SignOutEverywhere {
  const SignOutEverywhere(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.signOutEverywhere();
}
