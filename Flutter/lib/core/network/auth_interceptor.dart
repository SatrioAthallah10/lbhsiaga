import 'package:dio/dio.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/driver_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/order_local_data_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthInterceptor extends Interceptor {
  final Ref ref;

  AuthInterceptor(this.ref);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = ref.read(authLocalDataSourceProvider).getValidToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final currentDriverId =
          ref.read(authLocalDataSourceProvider).getSession()?.driverId;
      await ref.read(authLocalDataSourceProvider).clearSession();
      if (currentDriverId != null) {
        await ref
            .read(driverLocalDataSourceProvider)
            .clearDriver(currentDriverId);
        await ref
            .read(orderLocalDataSourceProvider)
            .clearOrders(driverId: currentDriverId);
      }
    }
    handler.next(err);
  }
}
