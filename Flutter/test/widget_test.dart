import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driver_delivery_app/main.dart';
import 'package:driver_delivery_app/domain/repositories/auth_repository.dart';
import 'package:driver_delivery_app/data/repositories/auth_repository_impl.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<bool> login({required String email, required String password}) async {
    return false;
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
  }) async {}

  @override
  Future<void> register({
    required String vehicleType,
    required String licensePlate,
    required String vehicleBrand,
    required String vehicleModel,
    required String vehicleColor,
    String? driverId,
  }) async {}

  @override
  Future<void> logout() async {}

  @override
  Future<bool> checkLoginStatus() async {
    // Return false to start the app in a logged-out state,
    // which should redirect to the LoginScreen.
    return false;
  }

  @override
  String? get currentDriverId => null;
}

void main() {
  testWidgets('App boots and redirects to Login Screen when unauthenticated', (WidgetTester tester) async {
    final mockAuthRepo = MockAuthRepository();

    // Build our app and trigger a frame.
    // ProviderScope allows us to override the AuthRepository to avoid actual Hive calls
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
        child: const DriverDeliveryApp(),
      ),
    );

    // Initial pump
    await tester.pump();
    
    // Pump frames to let the router and animations finish settling
    await tester.pumpAndSettle();

    // Verify that the LoginScreen is rendered by checking for a known text string on it
    expect(find.text('Welcome back,\nDriver! 👋'), findsOneWidget);
    expect(find.text('Sign in to start accepting deliveries'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2)); // Email and Password fields
  });
}
