import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/order_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/local/order_hive_model.dart';
import 'package:driver_delivery_app/data/models/remote/order_dto.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/domain/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderRepositoryImpl implements OrderRepository {
  final ApiClient apiClient;
  final OrderLocalDataSource localDataSource;
  final AuthLocalDataSource authLocalDataSource;

  OrderRepositoryImpl({
    required this.apiClient,
    required this.localDataSource,
    required this.authLocalDataSource,
  });

  String? _currentDriverId() {
    final session = authLocalDataSource.getSession();
    return session?.driverId;
  }

  @override
  Future<Order?> getActiveOrder() async {
    final driverId = _currentDriverId();
    if (driverId == null || driverId.isEmpty) {
      return null;
    }

    try {
      final response = await apiClient.getActiveAssignment();
      final items = _extractHistoryItems(response);
      if (items.isNotEmpty) {
        final dto = OrderDto.fromHistoryJson(items.first);
        final entity = dto.toEntity();
        await localDataSource.saveOrder(
          driverId: driverId,
          order: OrderHiveModel.fromEntity(entity),
        );
        return entity;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Order>> getOrderHistory() async {
    final driverId = _currentDriverId();
    if (driverId == null || driverId.isEmpty) {
      return const [];
    }

    final localOrders = localDataSource
        .getOrderHistory(driverId: driverId)
        .map((e) => e.toEntity())
        .toList();

    try {
      const limit = 50;
      final items = <Map<String, dynamic>>[];
      final seenSignatures = <String>{};

      for (var page = 1; page <= 50; page++) {
        final response = await apiClient.getDeliveryAssignmentHistory(
            page: page, limit: limit);
        final pageItems = _extractHistoryItems(response);

        if (pageItems.isEmpty) {
          break;
        }

        items.addAll(pageItems);

        final hasNewPageData = pageItems
            .map(_historyItemSignature)
            .whereType<String>()
            .any(seenSignatures.add);

        final paginationState = _extractPaginationState(response);
        if (paginationState.hasExplicitPagination) {
          if (!paginationState.hasNextPage) {
            break;
          }
          continue;
        }

        if (!hasNewPageData) {
          break;
        }
      }

      final remoteEntities = items
          .map(OrderDto.fromHistoryJson)
          .where((e) => e.id.isNotEmpty)
          .map((e) => e.toEntity())
          .toList();

      // Merge: Prefer remote data but keep local orders that might not be in remote yet
      final Map<String, Order> merged = {};
      for (var o in localOrders) {
        merged[o.id] = o;
      }
      for (var o in remoteEntities) {
        merged[o.id] = o;
      }

      final finalEntities = merged.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await localDataSource.saveOrders(
        driverId: driverId,
        orders: finalEntities.map((e) => OrderHiveModel.fromEntity(e)).toList(),
      );

      return finalEntities;
    } catch (e) {
      return localOrders;
    }
  }

  List<Map<String, dynamic>> _extractHistoryItems(dynamic response) {
    if (response is List) {
      return response
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    final root = _asMap(response);
    if (root == null) {
      return const [];
    }

    final directItems = _extractItemListFromMap(root);
    if (directItems.isNotEmpty) {
      return directItems;
    }

    final data = _asMap(root['data']);
    if (data == null) {
      return const [];
    }

    final nestedItems = _extractItemListFromMap(data);
    if (nestedItems.isNotEmpty) {
      return nestedItems;
    }

    final deepData = _asMap(data['data']);
    if (deepData == null) {
      return const [];
    }

    return _extractItemListFromMap(deepData);
  }

  List<Map<String, dynamic>> _extractItemListFromMap(
      Map<String, dynamic> source) {
    const listKeys = [
      'items',
      'rows',
      'results',
      'data',
      'docs',
      'history',
      'assignments',
      'records',
      'list',
    ];

    for (final key in listKeys) {
      final value = source[key];
      if (value is List) {
        return value
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }

    return const [];
  }

  _PaginationState _extractPaginationState(dynamic response) {
    final root = _asMap(response);
    if (root == null) {
      return const _PaginationState(
        hasExplicitPagination: false,
        hasNextPage: false,
      );
    }

    final data = _asMap(root['data']);
    final candidates = <Map<String, dynamic>>[
      root,
      if (_asMap(root['meta']) != null) _asMap(root['meta'])!,
      if (_asMap(root['pagination']) != null) _asMap(root['pagination'])!,
      if (data != null) data,
      if (data != null && _asMap(data['meta']) != null) _asMap(data['meta'])!,
      if (data != null && _asMap(data['pagination']) != null)
        _asMap(data['pagination'])!,
    ];

    for (final candidate in candidates) {
      final explicitHasNext = _bool(candidate['has_next']) ??
          _bool(candidate['hasNext']) ??
          _bool(candidate['has_more']) ??
          _bool(candidate['hasMore']);

      if (explicitHasNext != null) {
        return _PaginationState(
          hasExplicitPagination: true,
          hasNextPage: explicitHasNext,
        );
      }

      final currentPage = _int(candidate['page']) ??
          _int(candidate['current_page']) ??
          _int(candidate['currentPage']);
      final totalPages = _int(candidate['total_pages']) ??
          _int(candidate['totalPages']) ??
          _int(candidate['last_page']) ??
          _int(candidate['lastPage']);
      final nextPage =
          _int(candidate['next_page']) ?? _int(candidate['nextPage']);

      if (nextPage != null) {
        final hasNext = nextPage > 0 && (currentPage == null || nextPage > currentPage);
        return _PaginationState(
          hasExplicitPagination: true,
          hasNextPage: hasNext,
        );
      }

      if (currentPage != null && totalPages != null) {
        return _PaginationState(
          hasExplicitPagination: true,
          hasNextPage: currentPage < totalPages,
        );
      }
    }

    return const _PaginationState(
      hasExplicitPagination: false,
      hasNextPage: false,
    );
  }

  String? _historyItemSignature(Map<String, dynamic> item) {
    final signature = _string(item['assignment_id']) ??
        _string(item['assignmentId']) ??
        _string(item['order_id']) ??
        _string(item['id']) ??
        _string(_asMap(item['order'])?['id']);

    if (signature != null) {
      return signature;
    }

    return jsonEncode(item);
  }

  @override
  Future<void> acceptDeliveryAssignment(String assignmentId) async {
    await apiClient.acceptDeliveryAssignment(assignmentId);
  }

  @override
  Future<void> rejectDeliveryAssignment(String assignmentId) async {
    try {
      await apiClient.rejectDeliveryAssignment(assignmentId);
      return;
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) {
        rethrow;
      }

      final resolvedAssignmentId = await _resolveAssignmentId(assignmentId);
      if (resolvedAssignmentId == null ||
          resolvedAssignmentId == assignmentId) {
        rethrow;
      }

      await apiClient.rejectDeliveryAssignment(resolvedAssignmentId);
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, DeliveryStatus status) async {
    final request = UpdateOrderStatusRequest(
      status: _mapDeliveryStatusToApiStatus(status),
    );

    try {
      await apiClient.updateOrderStatus(orderId, request);
      return;
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) {
        rethrow;
      }
    }

    final assignmentId = await _resolveAssignmentId(orderId);
    if (assignmentId != null && assignmentId != orderId) {
      try {
        await apiClient.updateOrderStatus(assignmentId, request);
        return;
      } on DioException catch (error) {
        if (error.response?.statusCode != 404) {
          rethrow;
        }
      }
    }
  }

  Future<String?> _resolveAssignmentId(String orderId) async {
    try {
      final response = await apiClient.getAssignmentByOrderId(orderId);
      final root = _asMap(response);
      if (root == null) {
        return null;
      }

      final data = _asMap(root['data']) ?? root;
      return _string(data['assignment_id']) ??
          _string(data['assignmentId']) ??
          _string(data['id']) ??
          _string(_asMap(data['assignment'])?['id']) ??
          _string(_asMap(root['assignment'])?['id']);
    } catch (_) {
      return null;
    }
  }

  String _mapDeliveryStatusToApiStatus(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pickup:
        return 'picking_up';
      case DeliveryStatus.completed:
        return 'delivered';
      default:
        return status.name;
    }
  }

  @override
  Future<void> saveOrderLocally(Order order) async {
    final driverId = _currentDriverId();
    if (driverId == null || driverId.isEmpty) {
      return;
    }

    await localDataSource.saveOrder(
      driverId: driverId,
      order: OrderHiveModel.fromEntity(order),
    );
  }

  @override
  Future<Order?> getAssignmentById(String assignmentId) async {
    try {
      final response = await apiClient.getAssignmentById(assignmentId);
      final json = response['data'] ?? response;
      if (json != null && json is Map<String, dynamic>) {
        return OrderDto.fromHistoryJson(json).toEntity();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Order?> getAssignmentByOrderId(String orderId) async {
    try {
      final response = await apiClient.getAssignmentByOrderId(orderId);
      final json = response['data'] ?? response;
      if (json != null && json is Map<String, dynamic>) {
        return OrderDto.fromHistoryJson(json).toEntity();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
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

int? _int(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString());
}

bool? _bool(dynamic value) {
  if (value is bool) {
    return value;
  }

  if (value is num) {
    return value != 0;
  }

  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') {
      return true;
    }
    if (normalized == 'false' || normalized == '0') {
      return false;
    }
  }

  return null;
}

class _PaginationState {
  final bool hasExplicitPagination;
  final bool hasNextPage;

  const _PaginationState({
    required this.hasExplicitPagination,
    required this.hasNextPage,
  });
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    localDataSource: ref.watch(orderLocalDataSourceProvider),
    authLocalDataSource: ref.watch(authLocalDataSourceProvider),
  );
});
