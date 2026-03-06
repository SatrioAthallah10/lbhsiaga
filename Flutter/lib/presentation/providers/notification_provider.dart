import 'package:driver_delivery_app/data/repositories/notification_repository_impl.dart';
import 'package:driver_delivery_app/domain/entities/app_notification.dart';
import 'package:driver_delivery_app/domain/repositories/notification_repository.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationNotifier
    extends StateNotifier<AsyncValue<List<AppNotification>>> {
  final Ref ref;
  final String? driverId;

  NotificationNotifier(this.ref, this.driverId)
      : super(driverId == null
            ? const AsyncValue.data(<AppNotification>[])
            : const AsyncValue.loading()) {
    if (driverId != null) {
      fetchNotifications();
    }
  }

  Future<void> fetchNotifications({bool forceLoading = false}) async {
    if (driverId == null) {
      state = const AsyncValue.data(<AppNotification>[]);
      return;
    }

    if (forceLoading || !state.hasValue) {
      state = const AsyncValue.loading();
    }

    final requestDriverId = driverId;

    try {
      final repository = ref.read(notificationRepositoryProvider);
      final notifications = await repository.getNotifications();
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }

      notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = AsyncValue.data(notifications);
    } catch (error, stackTrace) {
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }

      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final currentList = state.valueOrNull;
    if (currentList == null || currentList.isEmpty) {
      return;
    }

    final requestDriverId = driverId;
    if (requestDriverId == null) {
      return;
    }

    final target = currentList.where((item) => item.id == notificationId);
    if (target.isEmpty || target.first.isRead) {
      return;
    }

    final repository = ref.read(notificationRepositoryProvider);
    await repository.markNotificationAsRead(notificationId);

    if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
      return;
    }

    final updated = currentList
        .map((item) => item.id == notificationId
            ? item.copyWith(isRead: true, readAt: DateTime.now())
            : item)
        .toList(growable: false);

    state = AsyncValue.data(updated);
  }

  Future<void> deleteById(String notificationId) async {
    final currentList = state.valueOrNull;
    if (currentList == null || currentList.isEmpty) {
      return;
    }

    final requestDriverId = driverId;
    if (requestDriverId == null) {
      return;
    }

    final repository = ref.read(notificationRepositoryProvider);
    await repository.deleteNotification(notificationId);

    if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
      return;
    }

    final updated = currentList
        .where((item) => item.id != notificationId)
        .toList(growable: false);
    state = AsyncValue.data(updated);
  }

  Future<void> createNotification(CreateNotificationPayload payload) async {
    final requestDriverId = driverId;
    if (requestDriverId == null) {
      return;
    }

    final repository = ref.read(notificationRepositoryProvider);
    await repository.createNotification(payload);

    if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
      return;
    }

    await fetchNotifications();
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier,
    AsyncValue<List<AppNotification>>>((ref) {
  final driverId = ref.watch(authenticatedDriverIdProvider);
  return NotificationNotifier(ref, driverId);
});
