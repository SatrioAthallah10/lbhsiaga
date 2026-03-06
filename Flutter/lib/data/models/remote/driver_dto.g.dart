// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverProfileResponseDto _$DriverProfileResponseDtoFromJson(
        Map<String, dynamic> json) =>
    DriverProfileResponseDto(
      success: json['success'] as bool,
      statusCode: (json['statusCode'] as num).toInt(),
      message: json['message'] as String,
      data: DriverProfileDto.fromJson(json['data'] as Map<String, dynamic>),
    );

DriverProfileDto _$DriverProfileDtoFromJson(Map<String, dynamic> json) =>
    DriverProfileDto(
      id: json['id'] as String,
      tenantId: json['tenantId'] as String?,
      userId: json['userId'] as String?,
      vehicleType: json['vehicleType'] as String,
      licensePlate: json['licensePlate'] as String,
      vehicleBrand: json['vehicleBrand'] as String,
      vehicleModel: json['vehicleModel'] as String,
      vehicleColor: json['vehicleColor'] as String,
      isOnline: json['isOnline'] as bool,
      isVerified: json['isVerified'] as bool?,
    );

DriverDto _$DriverDtoFromJson(Map<String, dynamic> json) => DriverDto(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      vehicleMake: json['vehicle_make'] as String,
      vehicleModel: json['vehicle_model'] as String,
      vehicleColor: json['vehicle_color'] as String,
      vehiclePlate: json['vehicle_plate'] as String,
      rating: (json['rating'] as num).toDouble(),
      tier: json['tier'] as String,
      totalEarnings: (json['total_earnings'] as num).toDouble(),
      todayEarnings: (json['today_earnings'] as num).toDouble(),
      totalDeliveries: (json['total_deliveries'] as num).toInt(),
      todayDeliveries: (json['today_deliveries'] as num).toInt(),
      isOnline: json['is_online'] as bool,
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$DriverDtoToJson(DriverDto instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'vehicle_make': instance.vehicleMake,
      'vehicle_model': instance.vehicleModel,
      'vehicle_color': instance.vehicleColor,
      'vehicle_plate': instance.vehiclePlate,
      'rating': instance.rating,
      'tier': instance.tier,
      'total_earnings': instance.totalEarnings,
      'today_earnings': instance.todayEarnings,
      'total_deliveries': instance.totalDeliveries,
      'today_deliveries': instance.todayDeliveries,
      'is_online': instance.isOnline,
      'avatar_url': instance.avatarUrl,
    };

Map<String, dynamic> _$VehicleRegistrationRequestDtoToJson(
        VehicleRegistrationRequestDto instance) =>
    <String, dynamic>{
      'vehicle_type': instance.vehicleType,
      'vehicle_plate': instance.vehiclePlate,
      'vehicle_make': instance.vehicleMake,
      'vehicle_model': instance.vehicleModel,
      'vehicle_color': instance.vehicleColor,
    };
