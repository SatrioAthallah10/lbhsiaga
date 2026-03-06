// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequestDto _$LoginRequestDtoFromJson(Map<String, dynamic> json) =>
    LoginRequestDto(
      email: json['email'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$LoginRequestDtoToJson(LoginRequestDto instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
    };

Map<String, dynamic> _$RegisterAccountRequestDtoToJson(
        RegisterAccountRequestDto instance) =>
    <String, dynamic>{
      'email': instance.email,
      'level': instance.level,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'role': instance.role,
      'countryId': instance.countryId,
      'provinceId': instance.provinceId,
      'districtId': instance.districtId,
      'subdistrictId': instance.subdistrictId,
      'nik': instance.nik,
      'phone': instance.phone,
      'birthDate': instance.birthDate,
      'gender': instance.gender,
      'fullAddress': instance.fullAddress,
      'photoUrl': instance.photoUrl,
      'password': instance.password,
    };

Map<String, dynamic> _$DriverRegisterRequestDtoToJson(
        DriverRegisterRequestDto instance) =>
    <String, dynamic>{
      'vehicleType': instance.vehicleType,
      'licensePlate': instance.licensePlate,
      'vehicleBrand': instance.vehicleBrand,
      'vehicleModel': instance.vehicleModel,
      'vehicleColor': instance.vehicleColor,
    };

AuthResponseDto _$AuthResponseDtoFromJson(Map<String, dynamic> json) =>
    AuthResponseDto(
      success: json['success'] as bool,
      statusCode: (json['statusCode'] as num).toInt(),
      message: json['message'] as String,
      data: AuthDataDto.fromJson(json['data'] as Map<String, dynamic>),
    );

AuthDataDto _$AuthDataDtoFromJson(Map<String, dynamic> json) => AuthDataDto(
      token: json['token'] as String,
      user: AuthUserDto.fromJson(json['user'] as Map<String, dynamic>),
    );

AuthUserDto _$AuthUserDtoFromJson(Map<String, dynamic> json) => AuthUserDto(
      id: json['id'] as String,
      email: json['email'] as String,
    );
