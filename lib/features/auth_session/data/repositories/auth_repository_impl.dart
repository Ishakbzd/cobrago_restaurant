import 'package:cobrago_restaurant/core/error/error_mapper.dart';
import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/core/storage/token_store.dart';
import 'package:cobrago_restaurant/features/auth_session/data/datasources/auth_remote_data_source.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/entities/device_session.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';
import 'package:dio/dio.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenStore tokenStore,
    ErrorMapper errorMapper = const ErrorMapper(),
  }) : _remote = remote,
       _tokenStore = tokenStore,
       _errorMapper = errorMapper;

  final AuthRemoteDataSource _remote;
  final TokenStore _tokenStore;
  final ErrorMapper _errorMapper;

  @override
  Future<Result<void>> signIn({
    required String identifier,
    required String password,
    String? deviceName,
  }) async {
    try {
      final token = await _remote.signIn(
        identifier: identifier,
        password: password,
        deviceName: deviceName,
      );
      await _tokenStore.write(token);
      return const Success<void>(null);
    } on DioException catch (e) {
      return FailureResult(_errorMapper.fromDioException(e));
    } on Object catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remote.signOut();
      await _tokenStore.clear();
      return const Success<void>(null);
    } on DioException catch (e) {
      await _tokenStore.clear();
      return FailureResult(_errorMapper.fromDioException(e));
    } on Object catch (_) {
      await _tokenStore.clear();
      return const FailureResult(NetworkFailure());
    }
  }

  @override
  Future<Result<void>> signOutEverywhere() async {
    try {
      await _remote.signOutEverywhere();
      await _tokenStore.clear();
      return const Success<void>(null);
    } on DioException catch (e) {
      return FailureResult(_errorMapper.fromDioException(e));
    } on Object catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<List<DeviceSession>>> listSessions() async {
    try {
      final sessions = await _remote.listSessions();
      return Success<List<DeviceSession>>(sessions);
    } on DioException catch (e) {
      return FailureResult(_errorMapper.fromDioException(e));
    } on Object catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<bool>> hasSession() async {
    try {
      final token = await _tokenStore.read();
      return Success(token != null && token.isNotEmpty);
    } on Object catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> clearLocalSession() async {
    try {
      await _tokenStore.clear();
      return const Success<void>(null);
    } on Object catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }
}
