import 'package:driver_delivery_app/domain/entities/app_notification.dart';

class CreateNotificationRequestDto {
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;

  const CreateNotificationRequestDto({
    required this.title,
    required this.body,
    required this.type,
    this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'message': body,
      'type': type,
      if (data != null) 'data': data,
    };
  }
}

class NotificationDto {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final Map<String, dynamic> metadata;

  const NotificationDto({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    required this.readAt,
    required this.metadata,
  });

  factory NotificationDto.fromJsonFlexible(Map<String, dynamic> json) {
    final metadataMap = _map(json['metadata']) ??
        _map(json['data']) ??
        _map(json['payload']) ??
        const <String, dynamic>{};

    final isRead = _bool(json['is_read']) ??
        _bool(json['isRead']) ??
        _bool(json['read']) ??
        (_string(json['status'])?.toLowerCase() == 'read');

    return NotificationDto(
      id: _string(json['id']) ??
          _string(json['_id']) ??
          _string(json['notification_id']) ??
          '',
      title: _string(json['title']) ??
          _string(json['subject']) ??
          _string(json['name']) ??
          'Notification',
      body: _string(json['body']) ??
          _string(json['message']) ??
          _string(json['content']) ??
          _string(json['description']) ??
          '-',
      type: _string(json['type']) ??
          _string(json['category']) ??
          _string(json['event']) ??
          'general',
      isRead: isRead,
      createdAt: _dateTime(json['created_at']) ??
          _dateTime(json['createdAt']) ??
          _dateTime(json['timestamp']) ??
          _dateTime(json['sent_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      readAt: _dateTime(json['read_at']) ?? _dateTime(json['readAt']),
      metadata: metadataMap,
    );
  }

  AppNotification toEntity() {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      isRead: isRead,
      createdAt: createdAt,
      readAt: readAt,
      metadata: metadata,
    );
  }
}

Map<String, dynamic>? _map(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

String? _string(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _dateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is num) {
    final raw = value.toInt();
    final normalizedMs = raw.abs() < 1000000000000 ? raw * 1000 : raw;
    return DateTime.fromMillisecondsSinceEpoch(normalizedMs);
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

bool? _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'read';
  }
  return null;
}
