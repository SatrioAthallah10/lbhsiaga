import 'package:driver_delivery_app/domain/entities/driver.dart';

abstract class DriverRepository {
  Future<Driver> getProfile();
  Future<void> updateOnlineStatus(bool isOnline);
  Future<void> registerVehicle({
    required String vehicleType,
    required String vehiclePlate,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleColor,
  });
  Future<void> updateLocation(double lat, double lng);
  Future<void> saveProfileLocally(Driver driver);
}
