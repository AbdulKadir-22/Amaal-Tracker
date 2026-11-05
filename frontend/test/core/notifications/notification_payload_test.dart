import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/core/notifications/notification_payload.dart';

void main() {
  group('NotificationPayload Tests', () {
    test('Serializes to JSON and deserializes correctly', () {
      const payload = NotificationPayload(
        type: 'salah',
        route: '/namaz',
        entityId: 'maghrib',
        historyId: 'hist_123',
      );

      final jsonStr = payload.toJson();
      final parsed = NotificationPayload.fromJson(jsonStr);

      expect(parsed.type, equals('salah'));
      expect(parsed.route, equals('/namaz'));
      expect(parsed.entityId, equals('maghrib'));
      expect(parsed.historyId, equals('hist_123'));
    });

    test('Gracefully handles null or malformed JSON payload without crashing', () {
      final nullPayload = NotificationPayload.fromJson(null);
      expect(nullPayload.type, equals('system'));
      expect(nullPayload.route, equals('/notifications'));

      final emptyPayload = NotificationPayload.fromJson('');
      expect(emptyPayload.type, equals('system'));

      final invalidJsonPayload = NotificationPayload.fromJson('invalid_json{]');
      expect(invalidJsonPayload.type, equals('system'));
      expect(invalidJsonPayload.route, equals('/notifications'));
    });
  });
}
