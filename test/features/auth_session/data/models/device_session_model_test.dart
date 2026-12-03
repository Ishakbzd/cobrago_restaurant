import 'package:cobrago_restaurant/features/auth_session/data/models/device_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeviceSessionModel', () {
    test('parses session json defensively', () {
      final model = DeviceSessionModel.fromJson(const {
        'id': 12,
        'name': 'Counter Tablet',
        'created_at': '2026-12-01T10:00:00Z',
        'last_used_at': '2026-12-01T11:00:00Z',
        'abilities': ['customer'], // Q-006 mismatch, ignored
      });

      expect(model.id, '12');
      expect(model.name, 'Counter Tablet');
      expect(model.createdAt, DateTime.utc(2026, 12, 1, 10));
      expect(model.lastUsedAt, DateTime.utc(2026, 12, 1, 11));
    });

    test('handles missing optional fields', () {
      final model = DeviceSessionModel.fromJson(const {'id': 'abc'});

      expect(model.id, 'abc');
      expect(model.name, 'Unknown device');
      expect(model.createdAt, isNull);
      expect(model.lastUsedAt, isNull);
    });
  });
}
