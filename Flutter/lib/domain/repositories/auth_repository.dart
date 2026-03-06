abstract class AuthRepository {
  Future<bool> login({required String email, required String password});
  Future<void> bootstrapRegistration({
    required String email,
    required String password,
    String? level,
    String? firstName,
    String? lastName,
    String role = 'delivery',
    String? countryId,
    String? provinceId,
    String? districtId,
    String? subdistrictId,
    String? nik,
    String? phone,
    String? birthDate,
    String? gender,
    String? fullAddress,
    String? photoUrl,
  });
  Future<void> register({
    required String vehicleType,
    required String licensePlate,
    required String vehicleBrand,
    required String vehicleModel,
    required String vehicleColor,
  });
  Future<void> logout();
  Future<bool> checkLoginStatus();
  String? get currentDriverId;
}
