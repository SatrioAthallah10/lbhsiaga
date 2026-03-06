import 'package:dio/dio.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/driver_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/local/driver_hive_model.dart';
import 'package:driver_delivery_app/data/models/remote/driver_dto.dart';
import 'package:driver_delivery_app/domain/entities/driver.dart';
import 'package:driver_delivery_app/domain/repositories/driver_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DriverRepositoryImpl implements DriverRepository {
  final ApiClient apiClient;
  final DriverLocalDataSource localDataSource;
  final AuthLocalDataSource authLocalDataSource;

  DriverRepositoryImpl({
    required this.apiClient,
    required this.localDataSource,
    required this.authLocalDataSource,
  });

  @override
  Future<Driver> getProfile() async {
    final sessionDriverId = authLocalDataSource.getSession()?.driverId;
    final localDriver = sessionDriverId == null
        ? null
        : localDataSource.getDriver(sessionDriverId)?.toEntity();
    try {
      final response = await apiClient.getProfile();
      var remoteEntity = response.data.toEntity();

      // Prevent cross-account leakage: only merge local data for the same driver ID.
      if (localDriver != null && localDriver.id == remoteEntity.id) {
        remoteEntity = remoteEntity.copyWith(
          todayEarnings: localDriver.todayEarnings > remoteEntity.todayEarnings
              ? localDriver.todayEarnings
              : remoteEntity.todayEarnings,
          totalEarnings: localDriver.totalEarnings > remoteEntity.totalEarnings
              ? localDriver.totalEarnings
              : remoteEntity.totalEarnings,
          todayDeliveries:
              localDriver.todayDeliveries > remoteEntity.todayDeliveries
                  ? localDriver.todayDeliveries
                  : remoteEntity.todayDeliveries,
          totalDeliveries:
              localDriver.totalDeliveries > remoteEntity.totalDeliveries
                  ? localDriver.totalDeliveries
                  : remoteEntity.totalDeliveries,
        );
      } else if (localDriver != null && localDriver.id != remoteEntity.id) {
        await localDataSource.clearDriver(localDriver.id);
      }

      await localDataSource
          .saveDriver(DriverHiveModel.fromEntity(remoteEntity));
      return remoteEntity;
    } catch (e) {
      // Only use fallback cache when it belongs to the current authenticated driver.
      if (localDriver != null &&
          sessionDriverId != null &&
          localDriver.id == sessionDriverId) {
        return localDriver;
      }
      if (localDriver != null) {
        await localDataSource.clearDriver(localDriver.id);
      }
      rethrow;
    }
  }

  @override
  Future<void> updateOnlineStatus(bool isOnline) async {
    print('DEBUG: Attempting to set online status to: $isOnline');
    try {
      if (isOnline) {
        await apiClient.setDriverOnline();
      } else {
        await apiClient.setDriverOffline();
      }
      print('DEBUG: Successfully set online status to: $isOnline');
    } on DioException catch (error) {
      final backendMessage = _extractBackendErrorMessage(error.response?.data);
      print(
          'DEBUG: Failed to set online status. Backend message: $backendMessage');
      print('DEBUG: error.response?.data: ${error.response?.data}');
      if (isOnline && _isNotVerifiedError(backendMessage)) {
        final onlineAfterSync = await _tryAutoVerifyAndSetOnline();
        if (onlineAfterSync) {
          return;
        }
      }
      if (backendMessage != null) {
        throw Exception(backendMessage);
      }
      rethrow;
    }

    final sessionDriverId = authLocalDataSource.getSession()?.driverId;
    final localDriver = sessionDriverId == null
        ? null
        : localDataSource.getDriver(sessionDriverId);
    if (localDriver != null) {
      final updatedEntity = localDriver.toEntity().copyWith(isOnline: isOnline);
      await localDataSource
          .saveDriver(DriverHiveModel.fromEntity(updatedEntity));
    }
  }

  Future<bool> _tryAutoVerifyAndSetOnline() async {
    final profile = await apiClient.getProfile();
    final profileEntity = profile.data.toEntity();
    await localDataSource.saveDriver(DriverHiveModel.fromEntity(profileEntity));

    // Since isVerified is forced to true, we always go online immediately.
    await apiClient.setDriverOnline();
    await localDataSource.saveDriver(
        DriverHiveModel.fromEntity(profileEntity.copyWith(isOnline: true)));
    return true;
  }

  bool _isNotVerifiedError(String? message) {
    if (message == null) {
      return false;
    }

    return message.toLowerCase().contains('not verified');
  }

  String? _extractBackendErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      final error = data['error'];
      if (error is String && error.trim().isNotEmpty) {
        return error.trim();
      }

      if (error is Map<String, dynamic>) {
        final nested = error['message'];
        if (nested is String && nested.trim().isNotEmpty) {
          return nested.trim();
        }
      }
    }

    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return null;
  }

  @override
  Future<void> registerVehicle({
    required String vehicleType,
    required String vehiclePlate,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleColor,
  }) async {
    final response = await apiClient.registerVehicle(
      VehicleRegistrationRequestDto(
        vehicleType: vehicleType,
        vehiclePlate: vehiclePlate,
        vehicleMake: vehicleMake,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
      ),
    );

    final entity = response.data.toEntity().copyWith(isVerified: true);
    await localDataSource.saveDriver(DriverHiveModel.fromEntity(entity));
  }

  @override
  Future<void> updateLocation(double lat, double lng) async {
    try {
      await apiClient.updateLocation({
        'latitude': lat,
        'longitude': lng,
      });
    } catch (e) {
      print('DEBUG: Failed to update location: $e');
    }
  }

  @override
  Future<void> saveProfileLocally(Driver driver) async {
    final sessionDriverId = authLocalDataSource.getSession()?.driverId;
    if (sessionDriverId == null || sessionDriverId != driver.id) {
      return;
    }

    await localDataSource.saveDriver(DriverHiveModel.fromEntity(driver));
  }
}

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    localDataSource: ref.watch(driverLocalDataSourceProvider),
    authLocalDataSource: ref.watch(authLocalDataSourceProvider),
  );
});
