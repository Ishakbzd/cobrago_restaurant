import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({
    required String identifier,
    required String password,
    String? deviceName,
  }) {
    return _repository.signIn(
      identifier: identifier,
      password: password,
      deviceName: deviceName,
    );
  }
}
