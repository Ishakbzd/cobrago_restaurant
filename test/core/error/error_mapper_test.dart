import 'package:cobrago_restaurant/core/error/error_mapper.dart';
import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorMapper', () {
    const mapper = ErrorMapper();

    test('maps known error codes from ERROR_MAP', () {
      final cases = <String, Failure>{
        'VALIDATION_ERROR': const ValidationFailure(
          fieldErrors: {
            'name': ['Required'],
          },
        ),
        'UNAUTHENTICATED': const UnauthenticatedFailure(),
        'FORBIDDEN': const ForbiddenFailure(),
        'NOT_FOUND': const NotFoundFailure(),
        'INVALID_STATE': const InvalidStateFailure(),
        'CONFLICT': const ConflictFailure(),
        'PAYMENT_DECLINED': const PaymentDeclinedFailure(),
        'RESTAURANT_UNAVAILABLE': const ValidationFailure(),
        'IDEMPOTENCY_MISMATCH': const IdempotencyMismatchFailure(),
      };

      for (final entry in cases.entries) {
        final failure = mapper.fromEnvelope(
          statusCode: 422,
          errorCode: entry.key,
          errors: entry.key == 'VALIDATION_ERROR'
              ? {
                  'name': ['Required'],
                }
              : null,
        );
        expect(failure, entry.value, reason: entry.key);
      }
    });

    test('unknown error code maps by HTTP status class', () {
      expect(
        mapper.fromEnvelope(statusCode: 401, errorCode: 'WEIRD'),
        const UnauthenticatedFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 403, errorCode: 'WEIRD'),
        const ForbiddenFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 404, errorCode: 'WEIRD'),
        const NotFoundFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 409, errorCode: 'WEIRD'),
        const ConflictFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 429, errorCode: 'WEIRD'),
        const RateLimitedFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 500, errorCode: 'WEIRD'),
        const ServerFailure(),
      );
      expect(
        mapper.fromEnvelope(statusCode: 418, errorCode: 'WEIRD'),
        const UnknownFailure(),
      );
    });

    test('dio no response maps to NetworkFailure', () {
      final failure = mapper.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/orders'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(failure, const NetworkFailure());
    });
  });
}
