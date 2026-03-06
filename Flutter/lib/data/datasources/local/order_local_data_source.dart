import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/data/models/local/order_hive_model.dart';

abstract class OrderLocalDataSource {
  Future<void> saveOrder({
    required String driverId,
    required OrderHiveModel order,
  });
  Future<void> saveOrders({
    required String driverId,
    required List<OrderHiveModel> orders,
  });
  List<OrderHiveModel> getOrderHistory({required String driverId});
  Future<void> clearOrders({String? driverId});
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  static const String boxName = 'order_history_box';

  final Box<OrderHiveModel> box;

  OrderLocalDataSourceImpl(this.box);

  String _scopedKey(String driverId, String orderId) => '$driverId::$orderId';

  bool _isDriverScopedKey(String key, String driverId) =>
      key.startsWith('$driverId::');

  @override
  Future<void> saveOrder({
    required String driverId,
    required OrderHiveModel order,
  }) async {
    await box.put(_scopedKey(driverId, order.id), order);
  }

  @override
  Future<void> saveOrders({
    required String driverId,
    required List<OrderHiveModel> orders,
  }) async {
    final scopedEntries = box.keys
        .whereType<String>()
        .where((key) => _isDriverScopedKey(key, driverId))
        .toList();
    if (scopedEntries.isNotEmpty) {
      await box.deleteAll(scopedEntries);
    }

    final map = <String, OrderHiveModel>{};
    for (final order in orders) {
      map[_scopedKey(driverId, order.id)] = order;
    }

    if (map.isNotEmpty) {
      await box.putAll(map);
    }
  }

  @override
  List<OrderHiveModel> getOrderHistory({required String driverId}) {
    final orders = box.toMap().entries
        .where((entry) =>
            entry.key is String &&
            _isDriverScopedKey(entry.key as String, driverId))
        .map((entry) => entry.value)
        .whereType<OrderHiveModel>()
        .toList();
    // Sort by createdAt descending
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  @override
  Future<void> clearOrders({String? driverId}) async {
    if (driverId == null || driverId.isEmpty) {
      await box.clear();
      return;
    }

    final scopedEntries = box.keys
        .whereType<String>()
        .where((key) => _isDriverScopedKey(key, driverId))
        .toList();
    if (scopedEntries.isNotEmpty) {
      await box.deleteAll(scopedEntries);
    }
  }
}

final orderLocalDataSourceProvider = Provider<OrderLocalDataSource>((ref) {
  return OrderLocalDataSourceImpl(
      Hive.box<OrderHiveModel>(OrderLocalDataSourceImpl.boxName));
});
