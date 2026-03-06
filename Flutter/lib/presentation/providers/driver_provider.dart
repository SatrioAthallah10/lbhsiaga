import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/domain/entities/driver.dart';
import 'package:driver_delivery_app/data/repositories/driver_repository_impl.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:driver_delivery_app/core/services/location_service.dart';
import 'dart:async';

const _emptyDriver = Driver(
  id: '',
  name: 'Loading...',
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

class DriverNotifier extends StateNotifier<Driver> {
  final Ref ref;
  final String? driverId;
  Timer? _locationTimer;
  final _locationService = LocationService();
  StreamSubscription? _locationSubscription;

  DriverNotifier(this.ref, this.driverId) : super(_emptyDriver) {
    if (driverId != null) {
      fetchProfile();
    }
  }

  Future<void> fetchProfile() async {
    final requestDriverId = driverId;
    if (requestDriverId == null) {
      state = _emptyDriver;
      return;
    }

    try {
      final repo = ref.read(driverRepositoryProvider);
      final driver = await repo.getProfile();
      if (driverId != requestDriverId) {
        return;
      }
      state = driver;
    } catch (_) {
      state = _emptyDriver.copyWith(id: requestDriverId);
    }
  }

  void clear() {
    state = _emptyDriver;
  }

  Future<void> setOnline(bool isOnline) {
    return toggleOnlineStatus(targetState: isOnline);
  }

  Future<void> toggleOnlineStatus({bool? targetState}) async {
    final newStatus = targetState ?? !state.isOnline;

    final repo = ref.read(driverRepositoryProvider);
    try {
      await repo.updateOnlineStatus(newStatus);
    } catch (e) {
      // Force local state even if backend fails (e.g. 400 Bad Request)
      print(
          'WARNING: Backend rejected online status update, but forcing local state: $e');
    }
    state = state.copyWith(isOnline: newStatus);

    if (newStatus) {
      _startLocationUpdates();
    } else {
      _stopLocationUpdates();
    }
  }

  void _startLocationUpdates() {
    _stopLocationUpdates();
    _locationService.startTracking();
    _locationSubscription = _locationService.locationStream.listen((position) {
      ref.read(driverRepositoryProvider).updateLocation(
            position.latitude,
            position.longitude,
          );
    });

    // Also update periodically just in case stream is quiet
    _locationTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      final pos = await _locationService.getCurrentLocation();
      if (pos != null) {
        ref.read(driverRepositoryProvider).updateLocation(
              pos.latitude,
              pos.longitude,
            );
      }
    });
  }

  void _stopLocationUpdates() {
    _locationTimer?.cancel();
    _locationTimer = null;
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _locationService.stopTracking();
  }

  Future<void> registerVehicle({
    required String vehicleType,
    required String vehiclePlate,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleColor,
  }) async {
    final repo = ref.read(driverRepositoryProvider);
    await repo.registerVehicle(
      vehicleType: vehicleType,
      vehiclePlate: vehiclePlate,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
    );

    state = state.copyWith(
      vehiclePlate: vehiclePlate,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      isVerified: true,
    );
  }

  void updateLocalVehicleInfo({
    required String vehiclePlate,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleColor,
  }) {
    state = state.copyWith(
      vehiclePlate: vehiclePlate,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      isVerified: true,
    );
  }

  Future<void> addEarnings(double amount) async {
    state = state.copyWith(
      todayEarnings: state.todayEarnings + amount,
      totalEarnings: state.totalEarnings + amount,
      todayDeliveries: state.todayDeliveries + 1,
      totalDeliveries: state.totalDeliveries + 1,
    );

    // Persist optimistic update locally
    final repo = ref.read(driverRepositoryProvider);
    await repo.saveProfileLocally(state);
  }

  @override
  void dispose() {
    _stopLocationUpdates();
    super.dispose();
  }
}

final driverProvider = StateNotifierProvider<DriverNotifier, Driver>((ref) {
  final driverId = ref.watch(authenticatedDriverIdProvider);
  return DriverNotifier(ref, driverId);
});

final driverOnlineProvider = Provider<bool>((ref) {
  return ref.watch(driverProvider).isOnline;
});
