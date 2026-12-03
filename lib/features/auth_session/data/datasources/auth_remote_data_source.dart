import 'package:cobrago_restaurant/features/auth_session/data/models/device_session_model.dart';
import 'package:dio/dio.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<String> signIn({
    required String identifier,
    required String password,
    String? deviceName,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'identifier': identifier,
        'password': password,
        if (deviceName != null && deviceName.isNotEmpty)
          'device_name': deviceName,
      },
    );

    final raw = response.data;
    final data = raw is Map<String, dynamic> ? raw['data'] ?? raw : raw;
    if (data is Map<String, dynamic>) {
      final token = data['token'];
      if (token is String && token.isNotEmpty) return token;
    }
    throw const FormatException('Missing token in sign-in response');
  }

  Future<List<DeviceSessionModel>> listSessions() async {
    final response = await _dio.get<dynamic>('/auth/sessions');
    final raw = response.data;
    final data = raw is Map<String, dynamic> ? raw['data'] ?? raw : raw;
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DeviceSessionModel.fromJson)
        .toList();
  }

  Future<void> signOut() async {
    await _dio.delete<void>('/auth/sessions/current');
  }

  Future<void> signOutEverywhere() async {
    await _dio.delete<void>('/auth/sessions');
  }
}
