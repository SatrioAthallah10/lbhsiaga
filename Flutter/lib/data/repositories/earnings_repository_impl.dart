import 'package:dio/dio.dart';
import 'package:driver_delivery_app/core/network/dio_client.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/repositories/order_repository_impl.dart';
import 'package:driver_delivery_app/domain/entities/earnings.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/domain/repositories/earnings_repository.dart';
import 'package:driver_delivery_app/domain/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EarningsRepositoryImpl implements EarningsRepository {
  final OrderRepository orderRepository;
  final AuthLocalDataSource authLocalDataSource;
  final Dio dio;
  final Map<String, List<EarningsTransaction>>
      _localPendingWithdrawalsByDriver = <String, List<EarningsTransaction>>{};

  EarningsRepositoryImpl({
    required this.orderRepository,
    required this.authLocalDataSource,
    required this.dio,
  });

  String? _currentDriverId() => authLocalDataSource.getSession()?.driverId;

  List<EarningsTransaction> _pendingWithdrawalsFor(String driverId) {
    return _localPendingWithdrawalsByDriver.putIfAbsent(
      driverId,
      () => <EarningsTransaction>[],
    );
  }

  @override
  Future<EarningsOverview> getOverview({
    List<Order>? localOrders,
    double? fallbackTotalEarnings,
    double? fallbackTodayEarnings,
    int? fallbackTotalTrips,
  }) async {
    final orders = localOrders ?? await orderRepository.getOrderHistory();
    final completedOrders = orders
        .where((order) => order.status == DeliveryStatus.completed)
        .toList();

    final orderTransactions = completedOrders
        .map(
          (order) => EarningsTransaction(
            id: order.id,
            title: 'Order Earnings #${order.id}',
            date: order.completedAt ?? order.createdAt,
            amount: order.price,
            type: EarningsTransactionType.earning,
            status: order.status.name,
          ),
        )
        .toList();

    final withdrawalTransactions = await _fetchWithdrawalTransactions();
    final allTransactions = [...orderTransactions, ...withdrawalTransactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    final totalEarningsFromOrders =
        completedOrders.fold<double>(0, (sum, order) => sum + order.price);
    final thisWeekEarnings = _sumEarningsInRange(
      completedOrders,
      _startOfDay(DateTime.now().subtract(const Duration(days: 6))),
      DateTime.now(),
    );
    final todayEarningsFromOrders = _sumEarningsInRange(
      completedOrders,
      _startOfDay(DateTime.now()),
      DateTime.now(),
    );
    final totalEarnings = [
      totalEarningsFromOrders,
      fallbackTotalEarnings ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    final todayEarnings = [
      todayEarningsFromOrders,
      fallbackTodayEarnings ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    final weeklyActivity = _buildWeeklyActivity(completedOrders);

    final completedWithdrawalsTotal = withdrawalTransactions
        .where(
            (transaction) => _isCompletedWithdrawalStatus(transaction.status))
        .fold<double>(0, (sum, tx) => sum + tx.amount.abs());
    final fallbackBalance = (totalEarnings - completedWithdrawalsTotal)
        .clamp(0, double.infinity)
        .toDouble();
    final availableBalance = await _fetchAvailableBalance(fallbackBalance);

    return EarningsOverview(
      totalEarnings: totalEarnings,
      thisWeekEarnings: thisWeekEarnings,
      todayEarnings: todayEarnings,
      totalTrips: _maxInt(completedOrders.length, fallbackTotalTrips ?? 0),
      availableBalance: availableBalance,
      weeklyActivity: weeklyActivity,
      transactions: allTransactions,
    );
  }

  @override
  Future<WithdrawalResult> submitWithdrawal(WithdrawalInput input) async {
    final driverId = _currentDriverId();
    if (driverId == null || driverId.isEmpty) {
      throw Exception('Session expired. Please sign in again.');
    }

    final payload = {
      'amount': input.amount,
      'payment_method': input.paymentMethod,
      'method': input.paymentMethod,
      'bank_name': input.bankName,
      'account_number': input.accountNumber,
      'account_holder_name': input.accountHolderName,
      'accountName': input.accountHolderName,
    };

    final endpoints = [
      '/api/delivery/driver/withdraw',
      '/api/delivery/driver/withdrawals',
      '/api/wallet/withdrawals',
      '/delivery/driver/withdraw',
      '/delivery/driver/withdrawals',
      '/wallet/withdrawals',
    ];

    String? lastErrorMessage;

    for (final endpoint in endpoints) {
      try {
        final response = await dio.post(endpoint, data: payload);
        final root = _asMap(response.data) ?? const <String, dynamic>{};
        final nested = _asMap(root['data']) ?? const <String, dynamic>{};

        final id = _string(root['id']) ??
            _string(root['transaction_id']) ??
            _string(root['withdrawal_id']) ??
            _string(nested['id']) ??
            _string(nested['transaction_id']) ??
            _string(nested['withdrawal_id']);

        final status = _string(root['status']) ?? _string(nested['status']);
        final message = _string(root['message']) ??
            _string(nested['message']) ??
            'Withdrawal requested successfully.';

        if (id == null && status == null) {
          lastErrorMessage =
              'Unexpected withdrawal response format from backend.';
          continue;
        }

        return WithdrawalResult(
          transactionId: id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          status: _normalizeWithdrawalStatus(status ?? 'pending'),
          message: message,
        );
      } on DioException catch (error) {
        final statusCode = error.response?.statusCode;
        if (statusCode == 404 || statusCode == 405) {
          lastErrorMessage = _toUserWithdrawalMessage(error);
          continue;
        }
        if (statusCode != null && statusCode >= 400 && statusCode < 500) {
          throw Exception(_toUserWithdrawalMessage(error));
        }
        if (!_isRecoverableWithdrawalError(error)) {
          throw Exception(_toUserWithdrawalMessage(error));
        }
        lastErrorMessage = _toUserWithdrawalMessage(error);
        continue;
      }
    }

    final localTransaction = _createLocalPendingWithdrawal(input);
    final pendingWithdrawals = _pendingWithdrawalsFor(driverId);
    pendingWithdrawals.removeWhere((tx) => tx.id == localTransaction.id);
    pendingWithdrawals.insert(0, localTransaction);

    return WithdrawalResult(
      transactionId: localTransaction.id,
      status: localTransaction.status,
      message: lastErrorMessage ??
          'Backend withdrawal API is not available yet. Saved locally as pending.',
    );
  }

  Future<List<EarningsTransaction>> _fetchWithdrawalTransactions() async {
    final driverId = _currentDriverId();
    if (driverId == null || driverId.isEmpty) {
      return const [];
    }

    final pendingWithdrawals = _pendingWithdrawalsFor(driverId);
    final endpoints = [
      '/api/delivery/driver/withdrawals',
      '/api/delivery/driver/withdraw/history',
      '/api/wallet/withdrawals',
      '/delivery/driver/withdrawals',
      '/delivery/driver/withdraw/history',
      '/wallet/withdrawals',
    ];

    for (final endpoint in endpoints) {
      try {
        final response = await dio.get(endpoint);
        final rawItems = _extractItems(response.data);
        final remoteTransactions = rawItems
            .map(_mapWithdrawalTransaction)
            .whereType<EarningsTransaction>()
            .toList();
        if (remoteTransactions.isNotEmpty) {
          return _mergeTransactions(remoteTransactions, pendingWithdrawals);
        }
        continue;
      } on DioException catch (error) {
        final statusCode = error.response?.statusCode;
        if (statusCode == 404 || statusCode == 405) {
          continue;
        }
        continue;
      }
    }

    if (pendingWithdrawals.isNotEmpty) {
      return _mergeTransactions(const [], pendingWithdrawals);
    }

    return const [];
  }

  EarningsTransaction _createLocalPendingWithdrawal(WithdrawalInput input) {
    final now = DateTime.now();
    return EarningsTransaction(
      id: 'local-wd-${now.microsecondsSinceEpoch}',
      title: 'Withdrawal (${input.paymentMethod})',
      date: now,
      amount: -input.amount.abs(),
      type: EarningsTransactionType.withdrawal,
      status: 'pending',
    );
  }

  List<EarningsTransaction> _mergeTransactions(
    List<EarningsTransaction> primary,
    List<EarningsTransaction> secondary,
  ) {
    final byId = <String, EarningsTransaction>{
      for (final tx in primary) tx.id: tx,
    };

    for (final tx in secondary) {
      byId.putIfAbsent(tx.id, () => tx);
    }

    return byId.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<double> _fetchAvailableBalance(double fallbackBalance) async {
    final endpoints = [
      '/api/delivery/driver/wallet',
      '/api/wallet/balance',
      '/api/wallet',
      '/delivery/driver/wallet',
      '/wallet/balance',
      '/wallet',
    ];

    for (final endpoint in endpoints) {
      try {
        final response = await dio.get(endpoint);
        final root = _asMap(response.data) ?? const <String, dynamic>{};
        final data = _asMap(root['data']) ?? root;
        final wallet = _asMap(data['wallet']) ?? _asMap(root['wallet']);
        final summary = _asMap(data['summary']) ?? _asMap(root['summary']);

        final parsed = _double(data['available_balance']) ??
            _double(data['availableBalance']) ??
            _double(data['withdrawable_balance']) ??
            _double(data['withdrawableBalance']) ??
            _double(data['wallet_balance']) ??
            _double(data['walletBalance']) ??
            _double(data['current_balance']) ??
            _double(data['currentBalance']) ??
            _double(data['balance']) ??
            _double(wallet?['available_balance']) ??
            _double(wallet?['availableBalance']) ??
            _double(wallet?['withdrawable_balance']) ??
            _double(wallet?['withdrawableBalance']) ??
            _double(wallet?['balance']) ??
            _double(summary?['available_balance']) ??
            _double(summary?['availableBalance']) ??
            _double(summary?['withdrawable_balance']) ??
            _double(summary?['withdrawableBalance']) ??
            _double(root['available_balance']) ??
            _double(root['availableBalance']) ??
            _double(root['balance']);

        if (parsed != null) {
          final normalized = parsed.clamp(0, double.infinity).toDouble();

          // Some wallet endpoints return 0 despite earnings data being present.
          // Fall back to computed balance in that case.
          if (normalized == 0 && fallbackBalance > 0) {
            continue;
          }

          return normalized;
        }
      } on DioException catch (error) {
        final statusCode = error.response?.statusCode;
        if (statusCode == 404 || statusCode == 405) {
          continue;
        }
      }
    }

    return fallbackBalance;
  }

  List<Map<String, dynamic>> _extractItems(dynamic response) {
    if (response is List) {
      return response
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    final root = _asMap(response);
    if (root == null) {
      return const [];
    }

    final direct = root['items'] ?? root['data'] ?? root['results'];
    if (direct is List) {
      return direct
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (direct is Map) {
      final nestedItems = direct['items'] ?? direct['rows'] ?? direct['data'];
      if (nestedItems is List) {
        return nestedItems
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    return const [];
  }

  EarningsTransaction? _mapWithdrawalTransaction(Map<String, dynamic> item) {
    final amount = (_double(item['amount']) ??
            _double(item['withdraw_amount']) ??
            _double(item['nominal']))
        ?.abs();

    final dateText = _string(item['created_at']) ??
        _string(item['createdAt']) ??
        _string(item['requested_at']) ??
        _string(item['requestedAt']);

    if (amount == null || dateText == null) {
      return null;
    }

    return EarningsTransaction(
      id: _string(item['id']) ??
          _string(item['withdrawal_id']) ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _string(item['method']) ??
          _string(item['payment_method']) ??
          'Withdrawal to Account',
      date: DateTime.tryParse(dateText) ?? DateTime.now(),
      amount: -amount,
      type: EarningsTransactionType.withdrawal,
      status: _normalizeWithdrawalStatus(_string(item['status']) ?? 'pending'),
    );
  }

  bool _isCompletedWithdrawalStatus(String status) {
    return _normalizeWithdrawalStatus(status) == 'completed';
  }

  String _normalizeWithdrawalStatus(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'succeeded':
      case 'paid':
      case 'approved':
      case 'done':
        return 'completed';
      case 'failed':
      case 'rejected':
      case 'cancelled':
      case 'canceled':
        return 'failed';
      default:
        return status.toLowerCase();
    }
  }

  List<DailyEarnings> _buildWeeklyActivity(List<Order> completedOrders) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (index) => _startOfDay(now.subtract(Duration(days: 6 - index))),
    );

    return days.map((day) {
      final next = day.add(const Duration(days: 1));
      final amount = completedOrders.where((order) {
        final timestamp = order.completedAt ?? order.createdAt;
        return !timestamp.isBefore(day) && timestamp.isBefore(next);
      }).fold<double>(0, (sum, order) => sum + order.price);

      return DailyEarnings(date: day, amount: amount);
    }).toList();
  }

  double _sumEarningsInRange(
    List<Order> orders,
    DateTime start,
    DateTime end,
  ) {
    return orders.where((order) {
      final timestamp = order.completedAt ?? order.createdAt;
      return !timestamp.isBefore(start) && !timestamp.isAfter(end);
    }).fold<double>(0, (sum, order) => sum + order.price);
  }

  DateTime _startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _toUserWithdrawalMessage(DioException error) {
    final statusCode = error.response?.statusCode;

    if (statusCode == 404 || statusCode == 405) {
      return 'Withdrawal endpoint is not available yet.';
    }

    if (statusCode == 400 || statusCode == 422) {
      final data = _asMap(error.response?.data);
      final backendMessage =
          _string(data?['message']) ?? _string(data?['error']);
      if (backendMessage != null) {
        return backendMessage;
      }
      return 'Invalid withdrawal request. Please check your input.';
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'Session expired. Please sign in again.';
    }

    if (statusCode != null && statusCode >= 500) {
      return 'Withdrawal service is unavailable right now. Please try again.';
    }

    if (_isRecoverableWithdrawalError(error)) {
      return 'Network issue. Check your connection and try again.';
    }

    return 'Unable to submit withdrawal right now.';
  }

  bool _isRecoverableWithdrawalError(DioException error) {
    final type = error.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError ||
        type == DioExceptionType.unknown) {
      return true;
    }

    final statusCode = error.response?.statusCode;
    if (statusCode != null && statusCode >= 500) {
      return true;
    }

    return false;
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

double? _double(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _maxInt(int a, int b) => a > b ? a : b;

final earningsRepositoryProvider = Provider<EarningsRepository>((ref) {
  return EarningsRepositoryImpl(
    orderRepository: ref.watch(orderRepositoryProvider),
    authLocalDataSource: ref.watch(authLocalDataSourceProvider),
    dio: ref.watch(dioClientProvider),
  );
});
