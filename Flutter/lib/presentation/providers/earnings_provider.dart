import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/data/repositories/earnings_repository_impl.dart';
import 'package:driver_delivery_app/domain/entities/earnings.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EarningsOverviewNotifier
    extends StateNotifier<AsyncValue<EarningsOverview>> {
  final Ref ref;
  final String? driverId;

  EarningsOverviewNotifier(this.ref, this.driverId)
      : super(driverId == null
            ? AsyncValue.data(_emptyOverview())
            : const AsyncValue.loading());

  Future<void> fetchOverview({
    List<Order>? localOrders,
    double? fallbackTotalEarnings,
    double? fallbackTodayEarnings,
    int? fallbackTotalTrips,
    bool forceLoading = false,
  }) async {
    if (driverId == null) {
      state = AsyncValue.data(_emptyOverview());
      return;
    }

    if (forceLoading || !state.hasValue) {
      state = const AsyncValue.loading();
    }

    final requestDriverId = driverId;

    try {
      final repository = ref.read(earningsRepositoryProvider);
      final overview = await repository.getOverview(
        localOrders: localOrders,
        fallbackTotalEarnings: fallbackTotalEarnings,
        fallbackTodayEarnings: fallbackTodayEarnings,
        fallbackTotalTrips: fallbackTotalTrips,
      );
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }
      state = AsyncValue.data(overview);
    } catch (error, stackTrace) {
      if (ref.read(authenticatedDriverIdProvider) != requestDriverId) {
        return;
      }
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

EarningsOverview _emptyOverview() {
  final now = DateTime.now();
  final days = List.generate(
    7,
    (index) => DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: 6 - index)),
  );

  return EarningsOverview(
    totalEarnings: 0,
    thisWeekEarnings: 0,
    todayEarnings: 0,
    totalTrips: 0,
    availableBalance: 0,
    weeklyActivity: days
        .map((day) => DailyEarnings(date: day, amount: 0))
        .toList(growable: false),
    transactions: const <EarningsTransaction>[],
  );
}

class WithdrawalController
    extends StateNotifier<AsyncValue<WithdrawalResult?>> {
  final Ref ref;

  WithdrawalController(this.ref) : super(const AsyncValue.data(null));

  Future<WithdrawalResult?> submit(WithdrawalInput input) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(earningsRepositoryProvider);
      final result = await repository.submitWithdrawal(input);
      state = AsyncValue.data(result);
      await ref
          .read(earningsOverviewProvider.notifier)
          .fetchOverview(
            fallbackTotalEarnings: ref.read(driverProvider).totalEarnings,
            fallbackTodayEarnings: ref.read(driverProvider).todayEarnings,
            fallbackTotalTrips: ref.read(driverProvider).totalDeliveries,
            forceLoading: false,
          );
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }

  void clearState() {
    state = const AsyncValue.data(null);
  }
}

final earningsOverviewProvider = StateNotifierProvider<EarningsOverviewNotifier,
    AsyncValue<EarningsOverview>>(
  (ref) {
    final driverId = ref.watch(authenticatedDriverIdProvider);
    final orderHistory = ref.watch(orderHistoryProvider);
    final driver = ref.watch(driverProvider);
    final notifier = EarningsOverviewNotifier(ref, driverId);

    if (driverId == null) {
      return notifier;
    }

    // Trigger initial fetch or update with local orders
    final localOrders = orderHistory.whenOrNull(data: (orders) => orders);
    notifier.fetchOverview(
      localOrders: localOrders,
      fallbackTotalEarnings: driver.totalEarnings,
      fallbackTodayEarnings: driver.todayEarnings,
      fallbackTotalTrips: driver.totalDeliveries,
    );

    return notifier;
  },
);

final withdrawalControllerProvider =
    StateNotifierProvider<WithdrawalController, AsyncValue<WithdrawalResult?>>(
  (ref) {
    ref.watch(authenticatedDriverIdProvider);
    return WithdrawalController(ref);
  },
);
