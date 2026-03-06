import 'package:driver_delivery_app/data/models/remote/notification_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationDto', () {
    test('parses snake_case payload safely', () {
      final dto = NotificationDto.fromJsonFlexible({
        'id': 'notif-1',
        'title': 'Order updated',
        'body': 'Your order has been assigned.',
        'type': 'order',
        'is_read': false,
        'created_at': '2026-03-07T10:00:00.000Z',
      });

      expect(dto.id, 'notif-1');
      expect(dto.title, 'Order updated');
      expect(dto.body, 'Your order has been assigned.');
      expect(dto.type, 'order');
      expect(dto.isRead, isFalse);
      expect(
          dto.createdAt.toUtc().toIso8601String(), '2026-03-07T10:00:00.000Z');
    });

    test('falls back for alternate payload keys', () {
      final dto = NotificationDto.fromJsonFlexible({
        '_id': 'notif-2',
        'subject': 'System',
        'message': 'Maintenance completed.',
        'status': 'read',
        'timestamp': 1709805600000,
      });

      expect(dto.id, 'notif-2');
      expect(dto.title, 'System');
      expect(dto.body, 'Maintenance completed.');
      expect(dto.isRead, isTrue);
      expect(dto.createdAt.millisecondsSinceEpoch, 1709805600000);
    });

    test('parses epoch seconds timestamps', () {
      final dto = NotificationDto.fromJsonFlexible({
        'id': 'notif-3',
        'title': 'Ping',
        'body': 'Server ping',
        'timestamp': 1709805600,
      });

      expect(dto.createdAt.millisecondsSinceEpoch, 1709805600000);
    });

    test('uses epoch fallback when created_at is invalid', () {
      final dto = NotificationDto.fromJsonFlexible({
        'id': 'notif-4',
        'title': 'Broken payload',
        'body': 'Missing timestamp',
        'created_at': 'not-a-date',
      });

      expect(dto.createdAt.millisecondsSinceEpoch, 0);
    });
  });

  group('CreateNotificationRequestDto', () {
    test('serializes required keys', () {
      const request = CreateNotificationRequestDto(
        title: 'Hello',
        body: 'World',
        type: 'system_test',
      );

      final json = request.toJson();

      expect(json['title'], 'Hello');
      expect(json['body'], 'World');
      expect(json['message'], 'World');
      expect(json['type'], 'system_test');
    });
  });
}
