import 'package:driver_delivery_app/domain/entities/app_notification.dart';

class CreateNotificationPayload {
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;

  const CreateNotificationPayload({
    required this.title,
    required this.body,
    this.type = 'general',
    this.data,
  });
}

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications();
  Future<void> createNotification(CreateNotificationPayload payload);
  Future<void> markNotificationAsRead(String id);
  Future<void> deleteNotification(String id);
}
