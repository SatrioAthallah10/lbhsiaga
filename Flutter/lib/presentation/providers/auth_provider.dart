import 'package:driver_delivery_app/data/repositories/auth_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─── Auth State ───────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<bool> {
  final Ref ref;
  String? _lastLoginError;
  String? _lastRegisterError;
  String? _lastRegistrationAuthError;

  String? get lastLoginError => _lastLoginError;
  String? get lastRegisterError => _lastRegisterError;
  String? get lastRegistrationAuthError => _lastRegistrationAuthError;

  AuthNotifier(this.ref) : super(false) {
    checkLoginStatus();
  }

  Future<bool> login({required String email, required String password}) async {
    _lastLoginError = null;
    final repo = ref.read(authRepositoryProvider);
    try {
      final success = await repo.login(email: email.trim(), password: password);
      if (success) {
        state = true;
      }
      return success;
    } catch (error) {
      _lastLoginError = _normalizeError(error);
      return false;
    }
  }

  Future<bool> register({
    required String vehicleType,
    required String licensePlate,
    required String vehicleBrand,
    required String vehicleModel,
    required String vehicleColor,
  }) async {
    _lastRegisterError = null;
    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.register(
        vehicleType: vehicleType,
        licensePlate: licensePlate,
        vehicleBrand: vehicleBrand,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
      );
      return true;
    } catch (error) {
      _lastRegisterError = _normalizeError(error);
      return false;
    }
  }

  Future<bool> bootstrapRegistrationAuth({
    required String email,
    required String password,
    String? level,
    String? firstName,
    String? lastName,
    String role = 'delivery',
    String? provinceId,
    String? districtId,
    String? subdistrictId,
    String? nik,
    String? phone,
    String? birthDate,
    String? gender,
    String? fullAddress,
    String? countryId,
    String? photoUrl,
  }) async {
    _lastRegistrationAuthError = null;
    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.bootstrapRegistration(
        email: email.trim(),
        password: password,
        level: level,
        firstName: firstName,
        lastName: lastName ?? "",
        role: role,
        countryId: countryId,
        provinceId: provinceId,
        districtId: districtId,
        subdistrictId: subdistrictId,
        nik: nik,
        phone: phone,
        birthDate: birthDate,
        gender: gender,
        fullAddress: fullAddress,
        photoUrl: photoUrl ?? "",
      );
      state = false;
      return true;
    } catch (error) {
      _lastRegistrationAuthError = _normalizeError(error);
      return false;
    }
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = false;
  }

  Future<void> checkLoginStatus() async {
    final repo = ref.read(authRepositoryProvider);
    state = await repo.checkLoginStatus();
  }

  String _normalizeError(Object error) {
    final raw = error.toString().trim();
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length).trim();
    }
    if (raw.isEmpty) {
      return 'Request failed. Please try again.';
    }
    return raw;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, bool>((ref) {
  return AuthNotifier(ref);
});

final authenticatedDriverIdProvider = Provider<String?>((ref) {
  final isAuthenticated = ref.watch(authProvider);
  if (!isAuthenticated) {
    return null;
  }

  final repository = ref.read(authRepositoryProvider);
  return repository.currentDriverId;
});
