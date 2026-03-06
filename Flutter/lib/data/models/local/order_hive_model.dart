import 'package:hive/hive.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';

@HiveType(typeId: 2)
class OrderHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String status;

  @HiveField(2)
  final String pickupAddress;

  @HiveField(3)
  final String deliveryAddress;

  @HiveField(4)
  final double pickupLat;

  @HiveField(5)
  final double pickupLng;

  @HiveField(6)
  final double deliveryLat;

  @HiveField(7)
  final double deliveryLng;

  @HiveField(8)
  final double price;

  @HiveField(9)
  final double distance;

  @HiveField(10)
  final String senderName;

  @HiveField(11)
  final String senderPhone;

  @HiveField(12)
  final String receiverName;

  @HiveField(13)
  final String receiverPhone;

  @HiveField(14)
  final String packageDescription;

  @HiveField(15)
  final int packageCount;

  @HiveField(16)
  final double packageWeight;

  @HiveField(17)
  final String storePickupName;

  @HiveField(18)
  final DateTime createdAt;

  @HiveField(19)
  final DateTime? acceptedAt;

  @HiveField(20)
  final DateTime? completedAt;

  OrderHiveModel({
    required this.id,
    required this.status,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.price,
    required this.distance,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    required this.packageDescription,
    required this.packageCount,
    required this.packageWeight,
    required this.storePickupName,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
  });

  factory OrderHiveModel.fromEntity(Order entity) {
    return OrderHiveModel(
      id: entity.id,
      status: entity.status.toString().split('.').last,
      pickupAddress: entity.pickupAddress,
      deliveryAddress: entity.deliveryAddress,
      pickupLat: entity.pickupLat,
      pickupLng: entity.pickupLng,
      deliveryLat: entity.deliveryLat,
      deliveryLng: entity.deliveryLng,
      price: entity.price,
      distance: entity.distance,
      senderName: entity.senderName,
      senderPhone: entity.senderPhone,
      receiverName: entity.receiverName,
      receiverPhone: entity.receiverPhone,
      packageDescription: entity.packageDescription,
      packageCount: entity.packageCount,
      packageWeight: entity.packageWeight,
      storePickupName: entity.storePickupName,
      createdAt: entity.createdAt,
      acceptedAt: entity.acceptedAt,
      completedAt: entity.completedAt,
    );
  }

  Order toEntity() {
    return Order(
      id: id,
      status: DeliveryStatus.values.firstWhere(
        (e) => e.toString().split('.').last == status,
        orElse: () => DeliveryStatus.pending,
      ),
      pickupAddress: pickupAddress,
      deliveryAddress: deliveryAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      deliveryLat: deliveryLat,
      deliveryLng: deliveryLng,
      price: price,
      distance: distance,
      senderName: senderName,
      senderPhone: senderPhone,
      receiverName: receiverName,
      receiverPhone: receiverPhone,
      packageDescription: packageDescription,
      packageCount: packageCount,
      packageWeight: packageWeight,
      storePickupName: storePickupName,
      createdAt: createdAt,
      acceptedAt: acceptedAt,
      completedAt: completedAt,
    );
  }
}

class OrderHiveModelAdapter extends TypeAdapter<OrderHiveModel> {
  @override
  final int typeId = 2;

  @override
  OrderHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderHiveModel(
      id: fields[0] as String,
      status: fields[1] as String,
      pickupAddress: fields[2] as String,
      deliveryAddress: fields[3] as String,
      pickupLat: fields[4] as double,
      pickupLng: fields[5] as double,
      deliveryLat: fields[6] as double,
      deliveryLng: fields[7] as double,
      price: fields[8] as double,
      distance: fields[9] as double,
      senderName: fields[10] as String,
      senderPhone: fields[11] as String,
      receiverName: fields[12] as String,
      receiverPhone: fields[13] as String,
      packageDescription: fields[14] as String,
      packageCount: fields[15] as int,
      packageWeight: fields[16] as double,
      storePickupName: fields[17] as String,
      createdAt: fields[18] as DateTime,
      acceptedAt: fields[19] as DateTime?,
      completedAt: fields[20] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, OrderHiveModel obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.status)
      ..writeByte(2)
      ..write(obj.pickupAddress)
      ..writeByte(3)
      ..write(obj.deliveryAddress)
      ..writeByte(4)
      ..write(obj.pickupLat)
      ..writeByte(5)
      ..write(obj.pickupLng)
      ..writeByte(6)
      ..write(obj.deliveryLat)
      ..writeByte(7)
      ..write(obj.deliveryLng)
      ..writeByte(8)
      ..write(obj.price)
      ..writeByte(9)
      ..write(obj.distance)
      ..writeByte(10)
      ..write(obj.senderName)
      ..writeByte(11)
      ..write(obj.senderPhone)
      ..writeByte(12)
      ..write(obj.receiverName)
      ..writeByte(13)
      ..write(obj.receiverPhone)
      ..writeByte(14)
      ..write(obj.packageDescription)
      ..writeByte(15)
      ..write(obj.packageCount)
      ..writeByte(16)
      ..write(obj.packageWeight)
      ..writeByte(17)
      ..write(obj.storePickupName)
      ..writeByte(18)
      ..write(obj.createdAt)
      ..writeByte(19)
      ..write(obj.acceptedAt)
      ..writeByte(20)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
