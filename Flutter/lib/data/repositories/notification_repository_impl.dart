import 'package:dio/dio.dart';
import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/remote/notification_dto.dart';
import 'package:driver_delivery_app/domain/entities/app_notification.dart';
import 'package:driver_delivery_app/domain/repositories/notification_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient apiClient;

  NotificationRepositoryImpl({required this.apiClient});

  @override
  Future<List<AppNotification>> getNotifications() async {
    try {
      final response = await _getNotificationsResponseWithFallback();
      final items = _extractNotificationItems(response);
      return items
          .map(NotificationDto.fromJsonFlexible)
          .where((dto) => dto.id.isNotEmpty)
          .map((dto) => dto.toEntity())
          .toList(growable: false);
    } on DioException catch (error) {
      if (_isNotFound(error)) {
        return const <AppNotification>[];
      }

      throw Exception(
          _mapApiError(error, fallback: 'Failed to load notifications.'));
    } on FormatException catch (error) {
      throw Exception(error.message);
    } catch (_) {
      throw Exception('Failed to load notifications.');
    }
  }

  @override
  Future<void> createNotification(CreateNotificationPayload payload) async {
    final request = CreateNotificationRequestDto(
      title: payload.title,
      body: payload.body,
      type: payload.type,
      data: payload.data,
    );

    try {
      await _createNotificationWithFallback(request);
    } on DioException catch (error) {
      throw Exception(
          _mapApiError(error, fallback: 'Failed to create notification.'));
    } catch (_) {
      throw Exception('Failed to create notification.');
    }
  }

  @override
  Future<void> markNotificationAsRead(String id) async {
    try {
      await apiClient.markNotificationAsRead(id);
    } on DioException catch (error) {
      throw Exception(_mapApiError(error,
          fallback: 'Failed to mark notification as read.'));
    } catch (_) {
      throw Exception('Failed to mark notification as read.');
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    try {
      await apiClient.deleteNotification(id);
    } on DioException catch (error) {
      throw Exception(
          _mapApiError(error, fallback: 'Failed to delete notification.'));
    } catch (_) {
      throw Exception('Failed to delete notification.');
    }
  }

  List<Map<String, dynamic>> _extractNotificationItems(dynamic response) {
    if (response == null) {
      return const <Map<String, dynamic>>[];
    }

    if (response is String) {
      final normalized = response.trim().toLowerCase();
      if (normalized.isEmpty ||
          normalized.contains('not_found') ||
          normalized.contains('not found') ||
          normalized.contains('no notifications')) {
        return const <Map<String, dynamic>>[];
      }
      throw const FormatException('Invalid notifications response format.');
    }

    if (response is List) {
      return response
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    if (response is! Map) {
      throw const FormatException('Invalid notifications response format.');
    }

    final root = Map<String, dynamic>.from(response);

    if (_looksLikeNotFoundPayload(root)) {
      return const <Map<String, dynamic>>[];
    }

    final directData = root['data'];
    if (directData is List) {
      return directData
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    if (directData is Map) {
      final dataMap = Map<String, dynamic>.from(directData);
      final dataItems = dataMap['items'];
      if (dataItems is List) {
        return dataItems
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false);
      }

      final nestedNotifications = dataMap['notifications'];
      if (nestedNotifications is List) {
        return nestedNotifications
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false);
      }
    }

    final items = root['items'];
    if (items is List) {
      return items
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    final notifications = root['notifications'];
    if (notifications is List) {
      return notifications
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    if (_looksLikeNotification(root)) {
      return [root];
    }

    return const <Map<String, dynamic>>[];
  }

  bool _looksLikeNotification(Map<String, dynamic> source) {
    final id = source['id'] ?? source['_id'] ?? source['notification_id'];
    final title = source['title'] ?? source['subject'];
    final body = source['body'] ?? source['message'] ?? source['content'];
    return id != null || title != null || body != null;
  }

  bool _looksLikeNotFoundPayload(Map<String, dynamic> source) {
    final statusCode = source['statusCode'] ?? source['status_code'];
    if (statusCode is num && statusCode.toInt() == 404) {
      return true;
    }

    final message = _extractBackendErrorMessage(source);
    if (message == null) {
      return false;
    }

    final normalized = message.toLowerCase();
    return normalized.contains('not_found') ||
        normalized.contains('not found') ||
        normalized.contains('no notifications');
  }

  String _mapApiError(DioException error, {required String fallback}) {
    final backendMessage = _extractBackendErrorMessage(error.response?.data);
    if (backendMessage != null) {
      return backendMessage;
    }

    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection to API timed out. Please try again.';
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please retry.';
      case DioExceptionType.connectionError:
        return 'Cannot reach API server. Check your internet connection.';
      case DioExceptionType.badResponse:
        if (statusCode != null) {
          return '$fallback (HTTP $statusCode)';
        }
        return fallback;
      case DioExceptionType.badCertificate:
        return 'TLS certificate validation failed for API connection.';
      case DioExceptionType.cancel:
        return 'Request was cancelled. Please retry.';
      case DioExceptionType.unknown:
        return error.message ?? fallback;
    }
  }

  bool _isNotFound(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 404) {
      return true;
    }

    final backendMessage = _extractBackendErrorMessage(error.response?.data);
    if (backendMessage == null) {
      return false;
    }

    final normalized = backendMessage.trim().toLowerCase();
    if (normalized.contains('not_found') || normalized.contains('not found')) {
      return true;
    }

    final fallbackMessage = error.message?.trim().toLowerCase();
    if (fallbackMessage == null) {
      return false;
    }

    return fallbackMessage.contains('not_found') ||
        fallbackMessage.contains('not found');
  }

  String? _extractBackendErrorMessage(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final message = map['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      final errorText = map['error'];
      if (errorText is String && errorText.trim().isNotEmpty) {
        return errorText.trim();
      }
      if (errorText is Map<String, dynamic>) {
        final nested = errorText['message'];
        if (nested is String && nested.trim().isNotEmpty) {
          return nested.trim();
        }
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return null;
  }

  Future<dynamic> _getNotificationsResponseWithFallback() async {
    DioException? lastError;

    final calls = <Future<dynamic> Function()>[
      apiClient.getNotifications,
      apiClient.getNotificationsWithSlash,
      apiClient.getNotificationsNoApi,
      apiClient.getNotificationsNoApiWithSlash,
    ];

    for (final call in calls) {
      try {
        return await call();
      } on DioException catch (error) {
        if (_isAuthenticationError(error)) {
          rethrow;
        }

        if (_isRecoverableForEndpointFallback(error)) {
          lastError = error;
          continue;
        }

        rethrow;
      }
    }

    if (lastError != null) {
      throw lastError;
    }

    return const <Map<String, dynamic>>[];
  }

  Future<void> _createNotificationWithFallback(
    CreateNotificationRequestDto request,
  ) async {
    DioException? lastError;

    final calls = <Future<dynamic> Function()>[
      () => apiClient.createNotification(request),
      () => apiClient.createNotificationWithSlash(request),
      () => apiClient.createNotificationNoApi(request),
      () => apiClient.createNotificationNoApiWithSlash(request),
    ];

    for (final call in calls) {
      try {
        await call();
        return;
      } on DioException catch (error) {
        if (_isAuthenticationError(error)) {
          rethrow;
        }

        if (_isRecoverableForEndpointFallback(error)) {
          lastError = error;
          continue;
        }

        rethrow;
      }
    }

    if (lastError != null) {
      throw lastError;
    }
  }

  bool _isRecoverableForEndpointFallback(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 404 ||
        statusCode == 301 ||
        statusCode == 302 ||
        statusCode == 307 ||
        statusCode == 308 ||
        statusCode == 405 ||
        (statusCode != null && statusCode >= 500 && statusCode < 600);
  }

  bool _isAuthenticationError(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 401 || statusCode == 403;
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
  );
});
