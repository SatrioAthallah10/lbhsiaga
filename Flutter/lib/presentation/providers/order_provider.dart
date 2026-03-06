import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/data/repositories/order_repository_impl.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';
import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/services/realtime/order_stream_service.dart';

// ─── Active Order Polling + WebSocket ────────────────────────────────────────

class ActiveOrderNotifier extends StateNotifier<Order?> {
  final Ref ref;
  Timer? _pollingTimer;
  StreamSubscription? _wsSubscription;
  StreamSubscription? _mockSubscription;
  final Set<String> _locallyRejectedOrderIds = <String>{};
  String? _activeDriverId;

  ActiveOrderNotifier(this.ref) : super(null) {
    _activeDriverId = ref.read(authenticatedDriverIdProvider);

    ref.listen<String?>(authenticatedDriverIdProvider, (_, next) {
      _handleAuthChange(next);
    });

    // Start polling if driver is online
    ref.listen<bool>(driverOnlineProvider, (previous, isOnline) {
      if (isOnline && _activeDriverId != null) {
        _startPolling();
        _connectWebSocket();
        _startMockStream();
      } else {
        _stopPolling();
        _disconnectWebSocket();
        _stopMockStream();
      }
    });

    if (ref.read(driverOnlineProvider) && _activeDriverId != null) {
      _startPolling();
      _connectWebSocket();
      _startMockStream();
    }
  }

  void _handleAuthChange(String? nextDriverId) {
    _activeDriverId = nextDriverId;
    _locallyRejectedOrderIds.clear();
    state = null;

    _stopPolling();
    _disconnectWebSocket();
    _stopMockStream();

    if (nextDriverId != null && ref.read(driverOnlineProvider)) {
      _startPolling();
      _connectWebSocket();
      _startMockStream();
    }
  }

  void _startMockStream() {
    _stopMockStream();
    final mockService = ref.read(orderStreamServiceProvider);
    _mockSubscription = mockService.stream.listen((order) {
      if (state == null && !_locallyRejectedOrderIds.contains(order.id)) {
        state = order;
      }
    });
    mockService.start();
  }

  void _stopMockStream() {
    _mockSubscription?.cancel();
    _mockSubscription = null;
    ref.read(orderStreamServiceProvider).stop();
  }

  void _connectWebSocket() {
    if (_activeDriverId == null) {
      return;
    }

    final authLocal = ref.read(authLocalDataSourceProvider);
    final token = authLocal.getValidToken();

    if (token == null || token.isEmpty) {
      print('DEBUG: Cannot connect WebSocket: No valid token found');
      return;
    }

    final wsClient = ref.read(webSocketClientProvider);
    wsClient.connect(token);
    _wsSubscription = wsClient.events.listen((data) {
      // WebSocket event received — refresh active order
      _fetchActiveOrder();
    });
  }

  void _disconnectWebSocket() {
    _wsSubscription?.cancel();
    _wsSubscription = null;
    ref.read(webSocketClientProvider).disconnect();
  }

  void _startPolling() {
    _stopPolling();
    _fetchActiveOrder();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _fetchActiveOrder();
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _fetchActiveOrder() async {
    final requestDriverId = _activeDriverId;
    if (requestDriverId == null) {
      state = null;
      return;
    }

    try {
      final repo = ref.read(orderRepositoryProvider);
      final activeOrder = await repo.getActiveOrder();
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }

      if (activeOrder != null &&
          !_locallyRejectedOrderIds.contains(activeOrder.id)) {
        state = activeOrder;
      } else if (activeOrder == null) {
        state = null;
      }
    } catch (_) {
      return;
    }
  }

  Future<void> acceptOrder(Order order) async {
    final repo = ref.read(orderRepositoryProvider);
    await repo.acceptDeliveryAssignment(order.id);
    _locallyRejectedOrderIds.remove(order.id);
    state = order.copyWith(
      status: DeliveryStatus.accepted,
      acceptedAt: DateTime.now(),
    );
  }

  Future<void> rejectOrder(Order order) async {
    final repo = ref.read(orderRepositoryProvider);
    try {
      await repo.rejectDeliveryAssignment(order.id);
    } on DioException catch (error) {
      final isNotFound = error.response?.statusCode == 404;
      final isMockOrder = order.id.startsWith('ORD-');
      if (!isNotFound && !isMockOrder) {
        rethrow;
      }
    }

    _locallyRejectedOrderIds.add(order.id);
    state = null;
  }

  Future<void> startPickup() async {
    if (state == null) return;
    final order = state!;
    final repo = ref.read(orderRepositoryProvider);
    await repo.updateOrderStatus(order.id, DeliveryStatus.pickup);
    state = order.copyWith(status: DeliveryStatus.pickup);
  }

  Future<void> startDelivering() async {
    if (state == null) return;
    final order = state!;
    final repo = ref.read(orderRepositoryProvider);
    await repo.updateOrderStatus(order.id, DeliveryStatus.delivering);
    state = order.copyWith(status: DeliveryStatus.delivering);
  }

  Future<void> completeDelivery() async {
    if (state == null) return;
    final order = state!;
    final repo = ref.read(orderRepositoryProvider);
    final completedOrder = order.copyWith(
      status: DeliveryStatus.completed,
      completedAt: DateTime.now(),
    );
    await repo.updateOrderStatus(order.id, DeliveryStatus.completed);
    await repo.saveOrderLocally(completedOrder);

    // Refresh history
    ref.read(orderHistoryProvider.notifier).addCompletedOrder(completedOrder);
    state = null;
  }

  void clearOrder() {
    state = null;
  }

  void simulateIncomingOrder() {
    ref.read(orderStreamServiceProvider).simulateOrder();
  }

  @override
  void dispose() {
    _stopPolling();
    _disconnectWebSocket();
    _stopMockStream();
    super.dispose();
  }
}

final activeOrderProvider =
    StateNotifierProvider<ActiveOrderNotifier, Order?>((ref) {
  return ActiveOrderNotifier(ref);
});

final incomingOrderStreamProvider = StreamProvider<Order>((ref) {
  final controller = StreamController<Order>();
  ref.listen<Order?>(activeOrderProvider, (previous, next) {
    if (next != null) {
      if (next.status == DeliveryStatus.pending && previous?.id != next.id) {
        controller.add(next);
      }
    }
  });

  ref.onDispose(() => controller.close());
  return controller.stream;
});

// ─── Order History ────────────────────────────────────────────────────────────

class OrderHistoryNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final Ref ref;
  final String? driverId;

  OrderHistoryNotifier(this.ref, this.driverId)
      : super(driverId == null
            ? const AsyncValue.data(<Order>[])
            : const AsyncValue.loading()) {
    if (driverId != null) {
      fetchHistory();
    }
  }

  void addCompletedOrder(Order order) {
    if (driverId == null) {
      return;
    }

    if (state.hasValue && state.value != null) {
      state = AsyncValue.data([order, ...state.value!]);
    } else {
      state = AsyncValue.data([order]);
    }
  }

  Future<void> fetchHistory() async {
    if (driverId == null) {
      state = const AsyncValue.data(<Order>[]);
      return;
    }

    if (!state.hasValue) {
      state = const AsyncValue.loading();
    }

    final requestDriverId = driverId;
    try {
      final repo = ref.read(orderRepositoryProvider);
      final orders = await repo.getOrderHistory();
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }
      state = AsyncValue.data(orders);
    } catch (e, st) {
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }
      state = AsyncValue.error(e, st);
    }
  }
}

final orderHistoryProvider =
    StateNotifierProvider<OrderHistoryNotifier, AsyncValue<List<Order>>>((ref) {
  final driverId = ref.watch(authenticatedDriverIdProvider);
  return OrderHistoryNotifier(ref, driverId);
});

final orderStreamServiceProvider = Provider<OrderStreamService>((ref) {
  final service = OrderStreamService();
  ref.onDispose(() => service.dispose());
  return service;
});
