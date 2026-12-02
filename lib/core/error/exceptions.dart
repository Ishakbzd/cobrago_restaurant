class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    this.errorCode,
    this.errors = const {},
    this.message,
  });

  final int? statusCode;
  final String? errorCode;
  final Map<String, dynamic> errors;
  final String? message;
}
