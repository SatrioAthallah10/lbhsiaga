/// App-wide constants for the Driver Delivery App
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'SwiftDeliver Driver';
  static const String appVersion = '1.0.0';

  // Mock API Delays
  static const Duration loginDelay = Duration(seconds: 2);
  static const Duration apiDelay = Duration(milliseconds: 800);

  // Order simulation intervals (seconds)
  static const int orderMinIntervalSec = 20;
  static const int orderMaxIntervalSec = 40;

  // Countdown timer (seconds) for incoming order acceptance
  static const int orderAcceptCountdownSec = 30;

  // Default Map Location (Jakarta, Indonesia)
  static const double defaultLat = -6.2088;
  static const double defaultLng = 106.8456;
  static const double defaultZoom = 14.0;

  // Mock Driver Info
  static const String mockDriverId = 'DRV-001';
  static const String mockDriverName = 'Alex Thompson';
  static const String mockDriverPhone = '+1 (555) 012-3456';
  static const String mockDriverVehicle = 'Toyota Prius';
  static const String mockDriverVehicleColor = 'Blue';
  static const String mockDriverPlate = 'ABC-1234';
  static const double mockDriverRating = 4.8;
  static const String mockDriverTier = 'Gold';

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Bottom Nav items
  static const List<String> navLabels = ['Home', 'Earnings', 'History', 'Profile'];
  static const List<String> navIcons = ['home', 'payments', 'history', 'person'];
}
