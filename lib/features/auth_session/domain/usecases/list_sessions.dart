import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/entities/device_session.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';

class ListSessions {
  const ListSessions(this._repository);

  final AuthRepository _repository;

  Future<Result<List<DeviceSession>>> call() => _repository.listSessions();
}
