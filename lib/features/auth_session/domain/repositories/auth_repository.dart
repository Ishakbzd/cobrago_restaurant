import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/entities/device_session.dart';

abstract class AuthRepository {
  Future<Result<void>> signIn({
    required String identifier,
    required String password,
    String? deviceName,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> signOutEverywhere();

  Future<Result<List<DeviceSession>>> listSessions();

  Future<Result<bool>> hasSession();

  Future<Result<void>> clearLocalSession();
}
