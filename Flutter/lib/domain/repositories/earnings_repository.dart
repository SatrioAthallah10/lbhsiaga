import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/domain/entities/earnings.dart';

abstract class EarningsRepository {
  Future<EarningsOverview> getOverview({
    List<Order>? localOrders,
    double? fallbackTotalEarnings,
    double? fallbackTodayEarnings,
    int? fallbackTotalTrips,
  });
  Future<WithdrawalResult> submitWithdrawal(WithdrawalInput input);
}
