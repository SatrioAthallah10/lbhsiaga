import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/data/models/local/driver_hive_model.dart';

abstract class DriverLocalDataSource {
  Future<void> saveDriver(DriverHiveModel driver);
  DriverHiveModel? getDriver(String driverId);
  Future<void> clearDriver(String driverId);
  Future<void> clearAllDrivers();
}

class DriverLocalDataSourceImpl implements DriverLocalDataSource {
  static const String boxName = 'driver_profile_box';

  final Box<DriverHiveModel> box;

  DriverLocalDataSourceImpl(this.box);

  @override
  Future<void> saveDriver(DriverHiveModel driver) async {
    await box.put(driver.id, driver);
  }

  @override
  DriverHiveModel? getDriver(String driverId) {
    return box.get(driverId);
  }

  @override
  Future<void> clearDriver(String driverId) async {
    await box.delete(driverId);
  }

  @override
  Future<void> clearAllDrivers() async {
    await box.clear();
  }
}

final driverLocalDataSourceProvider = Provider<DriverLocalDataSource>((ref) {
  return DriverLocalDataSourceImpl(
      Hive.box<DriverHiveModel>(DriverLocalDataSourceImpl.boxName));
});
