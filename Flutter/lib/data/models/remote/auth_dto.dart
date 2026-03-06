import 'package:json_annotation/json_annotation.dart';

part 'auth_dto.g.dart';

@JsonSerializable()
class LoginRequestDto {
  final String email;
  final String password;

  LoginRequestDto({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => _$LoginRequestDtoToJson(this);
}

@JsonSerializable(createFactory: false)
class RegisterAccountRequestDto {
  final String email;
  final String? level;
  final String? firstName;
  final String? lastName;
  final String role;
  final String? countryId;
  final String? provinceId;
  final String? districtId;
  final String? subdistrictId;
  final String? nik;
  final String? phone;
  final String? birthDate;
  final String? gender;
  final String? fullAddress;
  final String? photoUrl;
  final String password;

  RegisterAccountRequestDto({
    required this.email,
    this.level,
    this.firstName,
    this.lastName,
    this.role = 'delivery',
    this.countryId,
    this.provinceId,
    this.districtId,
    this.subdistrictId,
    this.nik,
    this.phone,
    this.birthDate,
    this.gender,
    this.fullAddress,
    this.photoUrl,
    required this.password,
  });

  Map<String, dynamic> toJson() => _$RegisterAccountRequestDtoToJson(this);
}

@JsonSerializable(createFactory: false)
class DriverRegisterRequestDto {
  final String vehicleType;
  final String licensePlate;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleColor;

  DriverRegisterRequestDto({
    required this.vehicleType,
    required this.licensePlate,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleColor,
  });

  Map<String, dynamic> toJson() => _$DriverRegisterRequestDtoToJson(this);
}

@JsonSerializable(createToJson: false)
class AuthResponseDto {
  final bool success;
  final int statusCode;
  final String message;
  final AuthDataDto data;

  AuthResponseDto({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class AuthDataDto {
  final String token;
  final AuthUserDto user;

  AuthDataDto({
    required this.token,
    required this.user,
  });

  factory AuthDataDto.fromJson(Map<String, dynamic> json) =>
      _$AuthDataDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class AuthUserDto {
  final String id;
  final String email;

  AuthUserDto({
    required this.id,
    required this.email,
  });

  factory AuthUserDto.fromJson(Map<String, dynamic> json) =>
      _$AuthUserDtoFromJson(json);
}
