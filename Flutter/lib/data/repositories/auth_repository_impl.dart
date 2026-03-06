import 'package:dio/dio.dart';
import 'package:driver_delivery_app/domain/entities/driver.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/driver_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/order_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/local/auth_session_hive_model.dart';
import 'package:driver_delivery_app/data/models/local/driver_hive_model.dart';
import 'package:driver_delivery_app/data/models/remote/auth_dto.dart';
import 'package:driver_delivery_app/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient apiClient;
  final AuthLocalDataSource localDataSource;
  final DriverLocalDataSource driverLocalDataSource;
  final OrderLocalDataSource orderLocalDataSource;

  AuthRepositoryImpl({
    required this.apiClient,
    required this.localDataSource,
    required this.driverLocalDataSource,
    required this.orderLocalDataSource,
  });

  @override
  Future<bool> login({required String email, required String password}) async {
    try {
      final previousSession = localDataSource.getSession();
      final previousDriverId = previousSession?.driverId;

      final response = await apiClient.login(
        LoginRequestDto(
          email: email,
          password: password,
        ),
      );

      final currentDriverId = response.data.user.id;

      if (previousDriverId != null && previousDriverId != currentDriverId) {
        await driverLocalDataSource.clearDriver(previousDriverId);
        await orderLocalDataSource.clearOrders(driverId: previousDriverId);
      }

      final cachedDriver = driverLocalDataSource.getDriver(currentDriverId);
      if (cachedDriver != null && cachedDriver.id != currentDriverId) {
        await driverLocalDataSource.clearDriver(cachedDriver.id);
      }

      // The backend doesn't return expires_in, so we'll default to 24 hours (86400 seconds)
      final expiryTime =
          DateTime.now().millisecondsSinceEpoch + (24 * 60 * 60 * 1000);

      await localDataSource.saveSession(AuthSessionHiveModel(
        token: response.data.token,
        driverId: currentDriverId,
        expiresAt: expiryTime,
      ));

      // After successful login and session save, fetch the driver profile to get the vehicle plate.
      try {
        final profileResponse = await apiClient.getProfile();
        if (profileResponse.success) {
          final profileEntity = profileResponse.data.toEntity();
          await driverLocalDataSource
              .saveDriver(DriverHiveModel.fromEntity(profileEntity));
        }
      } catch (e) {
        // Profile might not exist if vehicle is not registered yet. In this case, save an empty profile with ID so navigation works.
        final emptyEntity = Driver(
          id: response.data.user.id,
          name: 'Driver',
          phone: '',
          vehicleMake: '',
          vehicleModel: '',
          vehicleColor: '',
          vehiclePlate: '',
          rating: 0.0,
          tier: '',
          totalEarnings: 0.0,
          todayEarnings: 0.0,
          totalDeliveries: 0,
          todayDeliveries: 0,
          isOnline: false,
          isVerified: true,
        );
        await driverLocalDataSource
            .saveDriver(DriverHiveModel.fromEntity(emptyEntity));
      }

      return true;
    } on DioException catch (error) {
      throw Exception(_mapLoginError(error));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Failed to sign in. Please try again.');
    }
  }

  String _mapLoginError(DioException error) {
    final statusCode = error.response?.statusCode;
    final backendMessage = _extractBackendErrorMessage(error.response?.data);

    if (backendMessage != null) {
      final normalized = backendMessage.toLowerCase();
      if (normalized.contains('invalid email or password')) {
        return 'Invalid email or password. Please check your credentials and try again.';
      }
      return backendMessage;
    }

    if (statusCode == 401) {
      return 'Authentication failed. Please check your email and try again.';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection to API timed out. Check backend and API_BASE_URL.';
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please retry.';
      case DioExceptionType.connectionError:
        return 'Cannot reach API server. Check network and backend host.';
      case DioExceptionType.badResponse:
        if (statusCode != null) {
          return 'Login failed with HTTP $statusCode.';
        }
        return 'Server returned an invalid response.';
      case DioExceptionType.badCertificate:
        return 'TLS certificate validation failed for API connection.';
      case DioExceptionType.cancel:
        return 'Request was cancelled. Please retry.';
      case DioExceptionType.unknown:
        return error.message ?? 'Unknown error while signing in.';
    }
  }

  @override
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
  }) async {
    try {
      await apiClient.registerAccount(
        RegisterAccountRequestDto(
          email: email,
          level: level,
          firstName: firstName,
          lastName: lastName,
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
          photoUrl: photoUrl,
          password: password,
        ),
      );
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final backendMessage =
          _extractBackendErrorMessage(error.response?.data)?.toLowerCase();
      final accountAlreadyExists = statusCode == 409 ||
          (backendMessage?.contains('already exists') ?? false);

      if (!accountAlreadyExists) {
        throw Exception(_mapBootstrapRegistrationError(error));
      }
    }

    // Registration returns user to login flow; clear stale local session/profile
    // so the next sign-in cannot inherit previous account data.
    final existingDriverId = localDataSource.getSession()?.driverId;
    await localDataSource.clearSession();
    if (existingDriverId != null) {
      await driverLocalDataSource.clearDriver(existingDriverId);
      await orderLocalDataSource.clearOrders(driverId: existingDriverId);
    }

    // await login(email: email, password: password);
  }

  @override
  Future<void> register({
    required String vehicleType,
    required String licensePlate,
    required String vehicleBrand,
    required String vehicleModel,
    required String vehicleColor,
  }) async {
    try {
      final token = localDataSource.getValidToken();
      if (token == null || token.isEmpty) {
        throw Exception(
            'Authentication required. Please complete Step 1 account setup again.');
      }

      final response = await apiClient.registerDriver(
        DriverRegisterRequestDto(
          vehicleType: vehicleType,
          licensePlate: licensePlate,
          vehicleBrand: vehicleBrand,
          vehicleModel: vehicleModel,
          vehicleColor: vehicleColor,
        ),
      );

      if (response is Map<String, dynamic> && response['success'] == false) {
        final message = response['message'];
        if (message is String && message.trim().isNotEmpty) {
          throw Exception(message.trim());
        }
        throw Exception('Driver registration failed.');
      }

      // Successfully registered — update local cache to prevent redirect loop
      final sessionDriverId = localDataSource.getSession()?.driverId;
      final cachedDriver = sessionDriverId == null
          ? null
          : driverLocalDataSource.getDriver(sessionDriverId);
      if (cachedDriver != null) {
        final updatedEntity = cachedDriver.toEntity().copyWith(
              vehicleMake: vehicleBrand,
              vehicleModel: vehicleModel,
              vehicleColor: vehicleColor,
              vehiclePlate: licensePlate,
              isVerified: true,
            );
        await driverLocalDataSource
            .saveDriver(DriverHiveModel.fromEntity(updatedEntity));
      }
    } on DioException catch (error) {
      throw Exception(_mapRegisterError(error));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Failed to register driver. Please try again.');
    }
  }

  // --- Helpers ---

  String _mapRegisterError(DioException error) {
    final statusCode = error.response?.statusCode;
    final backendMessage = _extractBackendErrorMessage(error.response?.data);

    if (statusCode == 401) {
      if (backendMessage != null) {
        return _appendAuthenticationAction(backendMessage);
      }
      return 'Authentication required. Please complete Step 1 account setup again.';
    }

    if (backendMessage != null) {
      return backendMessage;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection to API timed out. Check backend and API_BASE_URL.';
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please retry.';
      case DioExceptionType.connectionError:
        return 'Cannot reach API server. Check network and backend host.';
      case DioExceptionType.badResponse:
        if (statusCode != null) {
          return 'Request failed with HTTP $statusCode.';
        }
        return 'Server returned an invalid response.';
      case DioExceptionType.badCertificate:
        return 'TLS certificate validation failed for API connection.';
      case DioExceptionType.cancel:
        return 'Request was cancelled. Please retry.';
      case DioExceptionType.unknown:
        return error.message ?? 'Unknown error while registering driver.';
    }
  }

  String _mapBootstrapRegistrationError(DioException error) {
    final statusCode = error.response?.statusCode;
    final backendMessage = _extractBackendErrorMessage(error.response?.data);

    if (backendMessage != null) {
      return backendMessage;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection to API timed out. Check backend and API_BASE_URL.';
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please retry.';
      case DioExceptionType.connectionError:
        return 'Cannot reach API server. Check network and backend host.';
      case DioExceptionType.badResponse:
        if (statusCode != null) {
          return 'Account setup failed with HTTP $statusCode.';
        }
        return 'Server returned an invalid response.';
      case DioExceptionType.badCertificate:
        return 'TLS certificate validation failed for API connection.';
      case DioExceptionType.cancel:
        return 'Request was cancelled. Please retry.';
      case DioExceptionType.unknown:
        return error.message ?? 'Unknown error while creating account.';
    }
  }

  String? _extractBackendErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      final errorText = data['error'];
      if (errorText is String && errorText.trim().isNotEmpty) {
        return errorText.trim();
      }
      if (errorText is Map<String, dynamic>) {
        final nestedMessage = errorText['message'];
        if (nestedMessage is String && nestedMessage.trim().isNotEmpty) {
          return nestedMessage.trim();
        }
      }

      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map<String, dynamic>) {
          final details = first['message'] ?? first['summary'];
          if (details is String && details.trim().isNotEmpty) {
            return details.trim();
          }
        }
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return null;
  }

  String _appendAuthenticationAction(String message) {
    final trimmed = message.trim();
    if (trimmed.endsWith('.')) {
      return '$trimmed Please complete Step 1/login again.';
    }
    return '$trimmed. Please complete Step 1/login again.';
  }

  @override
  Future<void> logout() async {
    final currentDriverId = localDataSource.getSession()?.driverId;
    await localDataSource.clearSession();
    if (currentDriverId != null) {
      await driverLocalDataSource.clearDriver(currentDriverId);
      await orderLocalDataSource.clearOrders(driverId: currentDriverId);
    }
  }

  @override
  Future<bool> checkLoginStatus() async {
    final session = localDataSource.getSession();
    return session != null && session.isValid;
  }

  @override
  String? get currentDriverId {
    final session = localDataSource.getSession();
    return session?.driverId;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    driverLocalDataSource: ref.watch(driverLocalDataSourceProvider),
    orderLocalDataSource: ref.watch(orderLocalDataSourceProvider),
  );
});
