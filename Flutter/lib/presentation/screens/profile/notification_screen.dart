import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/app_notification.dart';
import 'package:driver_delivery_app/domain/repositories/notification_repository.dart';
import 'package:driver_delivery_app/presentation/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  final Set<String> _markingIds = <String>{};
  final Set<String> _deletingIds = <String>{};
  bool _isCreatingTestNotification = false;

  Future<void> _onRefresh() {
    return ref.read(notificationProvider.notifier).fetchNotifications();
  }

  Future<void> _markAsRead(AppNotification notification) async {
    if (notification.isRead || _markingIds.contains(notification.id)) {
      return;
    }

    setState(() {
      _markingIds.add(notification.id);
    });

    try {
      await ref.read(notificationProvider.notifier).markAsRead(notification.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _markingIds.remove(notification.id);
        });
      }
    }
  }

  Future<void> _deleteNotification(AppNotification notification) async {
    if (_deletingIds.contains(notification.id)) {
      return;
    }

    setState(() {
      _deletingIds.add(notification.id);
    });

    try {
      await ref.read(notificationProvider.notifier).deleteById(notification.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification deleted')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(notification.id);
        });
      }
    }
  }

  Future<void> _createTestNotification() async {
    if (_isCreatingTestNotification) {
      return;
    }

    setState(() {
      _isCreatingTestNotification = true;
    });

    final now = DateTime.now();

    try {
      await ref.read(notificationProvider.notifier).createNotification(
            CreateNotificationPayload(
              title: 'Driver Update',
              body:
                  'Test notification created at ${DateFormat('HH:mm:ss').format(now)}',
              type: 'system_test',
              data: <String, dynamic>{
                'source': 'driver_app',
                'created_at': now.toIso8601String(),
              },
            ),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test notification created')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingTestNotification = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationProvider);
    final notifications =
        notificationsAsync.valueOrNull ?? const <AppNotification>[];
    final isInitialLoading =
        notificationsAsync.isLoading && notificationsAsync.valueOrNull == null;
    final errorMessage = notificationsAsync.hasError
        ? notificationsAsync.error.toString().replaceFirst('Exception: ', '')
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            onPressed:
                _isCreatingTestNotification ? null : _createTestNotification,
            icon: _isCreatingTestNotification
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.notification_add_outlined),
            tooltip: 'Create test notification',
          ),
          IconButton(
            onPressed: () => ref
                .read(notificationProvider.notifier)
                .fetchNotifications(forceLoading: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: isInitialLoading
          ? const Center(child: CircularProgressIndicator())
          : notificationsAsync.hasError &&
                  notificationsAsync.valueOrNull == null
              ? _ErrorState(onRetry: _onRefresh, message: errorMessage)
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: notifications.isEmpty
                      ? const _EmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: notifications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = notifications[index];
                            return _NotificationTile(
                              notification: item,
                              isMarking: _markingIds.contains(item.id),
                              isDeleting: _deletingIds.contains(item.id),
                              onMarkAsRead: () => _markAsRead(item),
                              onDelete: () => _deleteNotification(item),
                            );
                          },
                        ),
                ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final bool isMarking;
  final bool isDeleting;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.notification,
    required this.isMarking,
    required this.isDeleting,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final createdAt =
        DateFormat('MMM d, h:mm a').format(notification.createdAt);
    final statusText = notification.isRead ? 'Read' : 'Unread';
    final statusColor =
        notification.isRead ? AppColors.success : AppColors.warning;
    final statusBackground = notification.isRead
        ? AppColors.successContainer
        : AppColors.warningContainer;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: notification.isRead
                ? AppColors.outline
                : AppColors.primaryLight),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: notification.isRead
                ? AppColors.surfaceVariant
                : AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            notification.isRead
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            size: 20,
            color: notification.isRead
                ? AppColors.textSecondary
                : AppColors.primary,
          ),
        ),
        title: Text(
          notification.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusText,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    createdAt,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: isDeleting || isMarking
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : PopupMenuButton<_NotificationAction>(
                onSelected: (value) {
                  if (value == _NotificationAction.read) {
                    onMarkAsRead();
                    return;
                  }
                  onDelete();
                },
                itemBuilder: (_) => [
                  PopupMenuItem<_NotificationAction>(
                    value: _NotificationAction.read,
                    enabled: !notification.isRead,
                    child: const Text('Mark as read'),
                  ),
                  const PopupMenuItem<_NotificationAction>(
                    value: _NotificationAction.delete,
                    child: Text('Delete'),
                  ),
                ],
              ),
      ),
    );
  }
}

enum _NotificationAction { read, delete }

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.68,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.notifications_off_outlined,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 14),
                Text('No notifications yet', style: AppTextStyles.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Pull to refresh or create a test notification.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final Future<void> Function() onRetry;
  final String? message;

  const _ErrorState({required this.onRetry, this.message});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.68,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 14),
                Text('Failed to load notifications',
                    style: AppTextStyles.titleMedium),
                if (message != null && message!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
