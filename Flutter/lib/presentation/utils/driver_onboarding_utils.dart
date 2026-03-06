import 'package:driver_delivery_app/domain/entities/driver.dart';

const Set<String> _placeholderValues = {
  '-',
  '--',
  'n/a',
  'na',
  'null',
  'none',
  'unknown',
};

bool isDriverVehicleProfileIncomplete(Driver driver) {
  if (driver.id.trim().isEmpty) {
    return false;
  }

  final plate = driver.vehiclePlate.trim().toLowerCase();
  final make = driver.vehicleMake.trim().toLowerCase();
  final model = driver.vehicleModel.trim().toLowerCase();
  final color = driver.vehicleColor.trim().toLowerCase();

  return plate.isEmpty ||
      make.isEmpty ||
      model.isEmpty ||
      color.isEmpty ||
      _placeholderValues.contains(plate) ||
      _placeholderValues.contains(make) ||
      _placeholderValues.contains(model) ||
      _placeholderValues.contains(color);
}
