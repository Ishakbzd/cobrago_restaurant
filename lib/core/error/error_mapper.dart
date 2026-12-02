import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:dio/dio.dart';

class ErrorMapper {
  const ErrorMapper();

  Failure fromEnvelope({
    required int? statusCode,
    String? errorCode,
    Map<String, dynamic>? errors,
  }) {
    final code = errorCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) {
      switch (code) {
        case 'VALIDATION_ERROR':
        case 'RESTAURANT_UNAVAILABLE':
          return ValidationFailure(fieldErrors: _fieldErrors(errors));
        case 'UNAUTHENTICATED':
          return const UnauthenticatedFailure();
        case 'FORBIDDEN':
          return const ForbiddenFailure();
        case 'NOT_FOUND':
          return const NotFoundFailure();
        case 'INVALID_STATE':
          return const InvalidStateFailure();
        case 'CONFLICT':
          return const ConflictFailure();
        case 'PAYMENT_DECLINED':
          return const PaymentDeclinedFailure();
        case 'IDEMPOTENCY_MISMATCH':
          return const IdempotencyMismatchFailure();
      }
    }
    return fromStatusCode(statusCode);
  }

  Failure fromStatusCode(int? statusCode) {
    if (statusCode == null) return const NetworkFailure();
    if (statusCode == 401) return const UnauthenticatedFailure();
    if (statusCode == 402) return const PaymentDeclinedFailure();
    if (statusCode == 403) return const ForbiddenFailure();
    if (statusCode == 404) return const NotFoundFailure();
    if (statusCode == 409) return const ConflictFailure();
    if (statusCode == 422) return const ValidationFailure();
    if (statusCode == 429) return const RateLimitedFailure();
    if (statusCode >= 500 && statusCode < 600) return const ServerFailure();
    if (statusCode >= 400 && statusCode < 500) return const UnknownFailure();
    return const UnknownFailure();
  }

  Failure fromDioException(DioException exception) {
    final response = exception.response;
    if (response != null) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return fromEnvelope(
          statusCode: response.statusCode,
          errorCode: data['error_code'] as String?,
          errors: data['errors'] as Map<String, dynamic>?,
        );
      }
      return fromStatusCode(response.statusCode);
    }

    switch (exception.type) {
      case DioExceptionType.badResponse:
        return fromStatusCode(response?.statusCode);
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.unknown:
        return const NetworkFailure();
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();
    }
  }

  Map<String, List<String>> _fieldErrors(Map<String, dynamic>? errors) {
    if (errors == null) return const {};
    final mapped = <String, List<String>>{};
    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is List) {
        mapped[entry.key] = value.whereType<String>().toList();
      } else if (value is String) {
        mapped[entry.key] = [value];
      }
    }
    return mapped;
  }
}
