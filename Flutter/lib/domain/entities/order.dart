import 'package:flutter/material.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';

/// Delivery status codes matching mock API states
enum DeliveryStatus {
  pending,
  accepted,
  pickup,
  delivering,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case pending: return 'Pending';
      case accepted: return 'Accepted';
      case pickup: return 'Pickup';
      case delivering: return 'Delivering';
      case completed: return 'Completed';
      case cancelled: return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case pending: return AppColors.statusPending;
      case accepted: return AppColors.statusAccepted;
      case pickup: return AppColors.statusPickup;
      case delivering: return AppColors.statusDelivering;
      case completed: return AppColors.statusCompleted;
      case cancelled: return AppColors.error;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case pending: return AppColors.warningContainer;
      case accepted: return AppColors.primaryContainer;
      case pickup: return const Color(0xFFF3E5F5);
      case delivering: return const Color(0xFFE0F7FA);
      case completed: return AppColors.successContainer;
      case cancelled: return AppColors.errorContainer;
    }
  }
}

/// Order entity — pure Dart, no serialization
class Order {
  final String id;
  final String pickupAddress;
  final String deliveryAddress;
  final double pickupLat;
  final double pickupLng;
  final double deliveryLat;
  final double deliveryLng;
  final double price;
  final double distance; // in km
  final DeliveryStatus status;
  final String senderName;
  final String senderPhone;
  final String receiverName;
  final String receiverPhone;
  final String packageDescription;
  final int packageCount;
  final double packageWeight;
  final String storePickupName;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;

  const Order({
    required this.id,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.price,
    required this.distance,
    required this.status,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    required this.packageDescription,
    required this.packageCount,
    required this.packageWeight,
    required this.storePickupName,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
  });

  Order copyWith({
    String? id,
    String? pickupAddress,
    String? deliveryAddress,
    double? pickupLat,
    double? pickupLng,
    double? deliveryLat,
    double? deliveryLng,
    double? price,
    double? distance,
    DeliveryStatus? status,
    String? senderName,
    String? senderPhone,
    String? receiverName,
    String? receiverPhone,
    String? packageDescription,
    int? packageCount,
    double? packageWeight,
    String? storePickupName,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
  }) {
    return Order(
      id: id ?? this.id,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      deliveryLat: deliveryLat ?? this.deliveryLat,
      deliveryLng: deliveryLng ?? this.deliveryLng,
      price: price ?? this.price,
      distance: distance ?? this.distance,
      status: status ?? this.status,
      senderName: senderName ?? this.senderName,
      senderPhone: senderPhone ?? this.senderPhone,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      packageDescription: packageDescription ?? this.packageDescription,
      packageCount: packageCount ?? this.packageCount,
      packageWeight: packageWeight ?? this.packageWeight,
      storePickupName: storePickupName ?? this.storePickupName,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
