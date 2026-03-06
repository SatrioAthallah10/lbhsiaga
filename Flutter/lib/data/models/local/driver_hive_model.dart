import 'package:hive/hive.dart';
import 'package:driver_delivery_app/domain/entities/driver.dart';

@HiveType(typeId: 1)
class DriverHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String phone;

  @HiveField(3)
  final String vehicleMake;

  @HiveField(4)
  final String vehicleModel;

  @HiveField(5)
  final String vehicleColor;

  @HiveField(6)
  final String vehiclePlate;

  @HiveField(7)
  final double rating;

  @HiveField(8)
  final String tier;

  @HiveField(9)
  final double totalEarnings;

  @HiveField(10)
  final double todayEarnings;

  @HiveField(11)
  final int totalDeliveries;

  @HiveField(12)
  final int todayDeliveries;

  @HiveField(13)
  final bool isOnline;

  @HiveField(14)
  final bool isVerified;

  DriverHiveModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.rating,
    required this.tier,
    required this.totalEarnings,
    required this.todayEarnings,
    required this.totalDeliveries,
    required this.todayDeliveries,
    required this.isOnline,
    this.isVerified = true,
  });

  factory DriverHiveModel.fromEntity(Driver entity) {
    return DriverHiveModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      vehicleMake: entity.vehicleMake,
      vehicleModel: entity.vehicleModel,
      vehicleColor: entity.vehicleColor,
      vehiclePlate: entity.vehiclePlate,
      rating: entity.rating,
      tier: entity.tier,
      totalEarnings: entity.totalEarnings,
      todayEarnings: entity.todayEarnings,
      totalDeliveries: entity.totalDeliveries,
      todayDeliveries: entity.todayDeliveries,
      isOnline: entity.isOnline,
      isVerified: entity.isVerified,
    );
  }

  Driver toEntity() {
    return Driver(
      id: id,
      name: name,
      phone: phone,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      vehiclePlate: vehiclePlate,
      rating: rating,
      tier: tier,
      totalEarnings: totalEarnings,
      todayEarnings: todayEarnings,
      totalDeliveries: totalDeliveries,
      todayDeliveries: todayDeliveries,
      isOnline: isOnline,
      isVerified: true,
    );
  }
}

class DriverHiveModelAdapter extends TypeAdapter<DriverHiveModel> {
  @override
  final int typeId = 1;

  @override
  DriverHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DriverHiveModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      vehicleMake: fields[3] as String,
      vehicleModel: fields[4] as String,
      vehicleColor: fields[5] as String,
      vehiclePlate: fields[6] as String,
      rating: fields[7] as double,
      tier: fields[8] as String,
      totalEarnings: fields[9] as double,
      todayEarnings: fields[10] as double,
      totalDeliveries: fields[11] as int,
      todayDeliveries: fields[12] as int,
      isOnline: fields[13] as bool,
      isVerified: fields[14] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, DriverHiveModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.vehicleMake)
      ..writeByte(4)
      ..write(obj.vehicleModel)
      ..writeByte(5)
      ..write(obj.vehicleColor)
      ..writeByte(6)
      ..write(obj.vehiclePlate)
      ..writeByte(7)
      ..write(obj.rating)
      ..writeByte(8)
      ..write(obj.tier)
      ..writeByte(9)
      ..write(obj.totalEarnings)
      ..writeByte(10)
      ..write(obj.todayEarnings)
      ..writeByte(11)
      ..write(obj.totalDeliveries)
      ..writeByte(12)
      ..write(obj.todayDeliveries)
      ..writeByte(13)
      ..write(obj.isOnline)
      ..writeByte(14)
      ..write(obj.isVerified);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
