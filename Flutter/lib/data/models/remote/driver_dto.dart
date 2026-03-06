import 'package:driver_delivery_app/domain/entities/driver.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_dto.g.dart';

@JsonSerializable(createToJson: false)
class DriverProfileResponseDto {
  final bool success;
  final int statusCode;
  final String message;
  final DriverProfileDto data;

  DriverProfileResponseDto({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory DriverProfileResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DriverProfileResponseDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class DriverProfileDto {
  final String id;
  @JsonKey(name: 'tenantId')
  final String? tenantId;
  @JsonKey(name: 'userId')
  final String? userId;
  @JsonKey(name: 'vehicleType')
  final String vehicleType;
  @JsonKey(name: 'licensePlate')
  final String licensePlate;
  @JsonKey(name: 'vehicleBrand')
  final String vehicleBrand;
  @JsonKey(name: 'vehicleModel')
  final String vehicleModel;
  @JsonKey(name: 'vehicleColor')
  final String vehicleColor;
  @JsonKey(name: 'isOnline')
  final bool isOnline;
  @JsonKey(name: 'isVerified')
  final bool? isVerified;

  DriverProfileDto({
    required this.id,
    this.tenantId,
    this.userId,
    required this.vehicleType,
    required this.licensePlate,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.isOnline,
    bool? isVerified,
  }) : isVerified = true;

  factory DriverProfileDto.fromJson(Map<String, dynamic> json) =>
      _$DriverProfileDtoFromJson(json);

  Driver toEntity({String name = 'Driver', String phone = ''}) {
    return Driver(
      id: id,
      name: name,
      phone: phone,
      vehicleMake: vehicleBrand,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      vehiclePlate: licensePlate,
      rating: 5.0,
      tier: 'Standard',
      totalEarnings: 0.0,
      todayEarnings: 0.0,
      totalDeliveries: 0,
      todayDeliveries: 0,
      isOnline: isOnline,
      isVerified: true,
    );
  }
}

@JsonSerializable()
class DriverDto {
  final String id;
  final String name;
  final String phone;
  @JsonKey(name: 'vehicle_make')
  final String vehicleMake;
  @JsonKey(name: 'vehicle_model')
  final String vehicleModel;
  @JsonKey(name: 'vehicle_color')
  final String vehicleColor;
  @JsonKey(name: 'vehicle_plate')
  final String vehiclePlate;
  final double rating;
  final String tier;
  @JsonKey(name: 'total_earnings')
  final double totalEarnings;
  @JsonKey(name: 'today_earnings')
  final double todayEarnings;
  @JsonKey(name: 'total_deliveries')
  final int totalDeliveries;
  @JsonKey(name: 'today_deliveries')
  final int todayDeliveries;
  @JsonKey(name: 'is_online')
  final bool isOnline;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  DriverDto({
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
    this.avatarUrl,
  });

  factory DriverDto.fromJson(Map<String, dynamic> json) =>
      _$DriverDtoFromJson(json);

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
      avatarUrl: avatarUrl,
    );
  }
}

@JsonSerializable(createFactory: false)
class VehicleRegistrationRequestDto {
  @JsonKey(name: 'vehicle_type')
  final String vehicleType;
  @JsonKey(name: 'vehicle_plate')
  final String vehiclePlate;
  @JsonKey(name: 'vehicle_make')
  final String vehicleMake;
  @JsonKey(name: 'vehicle_model')
  final String vehicleModel;
  @JsonKey(name: 'vehicle_color')
  final String vehicleColor;

  VehicleRegistrationRequestDto({
    required this.vehicleType,
    required this.vehiclePlate,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleColor,
  });

  Map<String, dynamic> toJson() => _$VehicleRegistrationRequestDtoToJson(this);
}
