/// Driver entity — pure Dart, no serialization
class Driver {
  final String id;
  final String name;
  final String phone;
  final String vehicleMake;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;
  final double rating;
  final String tier; // e.g. Gold, Silver
  final double totalEarnings;
  final double todayEarnings;
  final int totalDeliveries;
  final int todayDeliveries;
  final bool isOnline;
  final bool isVerified;
  final String? avatarUrl;

  const Driver({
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
    this.isVerified = true,
    this.avatarUrl,
  });

  String get vehicleInfo =>
      '$vehicleMake $vehicleModel • $vehicleColor ($vehiclePlate)';
  String get formattedRating => rating.toStringAsFixed(1);

  Driver copyWith({
    String? id,
    String? name,
    String? phone,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColor,
    String? vehiclePlate,
    double? rating,
    String? tier,
    double? totalEarnings,
    double? todayEarnings,
    int? totalDeliveries,
    int? todayDeliveries,
    bool? isOnline,
    bool? isVerified,
    String? avatarUrl,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      rating: rating ?? this.rating,
      tier: tier ?? this.tier,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      todayDeliveries: todayDeliveries ?? this.todayDeliveries,
      isOnline: isOnline ?? this.isOnline,
      isVerified: isVerified ?? this.isVerified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
