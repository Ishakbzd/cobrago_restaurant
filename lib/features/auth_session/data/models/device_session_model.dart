import 'package:cobrago_restaurant/features/auth_session/domain/entities/device_session.dart';

class DeviceSessionModel extends DeviceSession {
  const DeviceSessionModel({
    required super.id,
    required super.name,
    super.createdAt,
    super.lastUsedAt,
  });

  factory DeviceSessionModel.fromJson(Map<String, dynamic> json) {
    return DeviceSessionModel(
      id: json['id']?.toString() ?? '',
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'Unknown device',
      createdAt: _parseDate(json['created_at']),
      lastUsedAt: _parseDate(json['last_used_at']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc();
  }
}
