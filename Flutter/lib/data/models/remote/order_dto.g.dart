// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDto _$OrderDtoFromJson(Map<String, dynamic> json) => OrderDto(
      id: json['id'] as String,
      pickupAddress: json['pickup_address'] as String,
      deliveryAddress: json['delivery_address'] as String,
      pickupLat: (json['pickup_lat'] as num).toDouble(),
      pickupLng: (json['pickup_lng'] as num).toDouble(),
      deliveryLat: (json['delivery_lat'] as num).toDouble(),
      deliveryLng: (json['delivery_lng'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      distance: (json['distance'] as num).toDouble(),
      status: json['status'] as String,
      senderName: json['sender_name'] as String,
      senderPhone: json['sender_phone'] as String,
      receiverName: json['receiver_name'] as String,
      receiverPhone: json['receiver_phone'] as String,
      packageDescription: json['package_description'] as String,
      packageCount: (json['package_count'] as num).toInt(),
      packageWeight: (json['package_weight'] as num).toDouble(),
      storePickupName: json['store_pickup_name'] as String,
      createdAt: json['created_at'] as String,
      acceptedAt: json['accepted_at'] as String?,
      completedAt: json['completed_at'] as String?,
    );

Map<String, dynamic> _$OrderDtoToJson(OrderDto instance) => <String, dynamic>{
      'id': instance.id,
      'pickup_address': instance.pickupAddress,
      'delivery_address': instance.deliveryAddress,
      'pickup_lat': instance.pickupLat,
      'pickup_lng': instance.pickupLng,
      'delivery_lat': instance.deliveryLat,
      'delivery_lng': instance.deliveryLng,
      'price': instance.price,
      'distance': instance.distance,
      'status': instance.status,
      'sender_name': instance.senderName,
      'sender_phone': instance.senderPhone,
      'receiver_name': instance.receiverName,
      'receiver_phone': instance.receiverPhone,
      'package_description': instance.packageDescription,
      'package_count': instance.packageCount,
      'package_weight': instance.packageWeight,
      'store_pickup_name': instance.storePickupName,
      'created_at': instance.createdAt,
      'accepted_at': instance.acceptedAt,
      'completed_at': instance.completedAt,
    };

UpdateOrderStatusRequest _$UpdateOrderStatusRequestFromJson(
        Map<String, dynamic> json) =>
    UpdateOrderStatusRequest(
      status: json['status'] as String,
      failureReason: json['failureReason'] as String?,
    );

Map<String, dynamic> _$UpdateOrderStatusRequestToJson(
        UpdateOrderStatusRequest instance) =>
    <String, dynamic>{
      'status': instance.status,
      'failureReason': instance.failureReason,
    };
