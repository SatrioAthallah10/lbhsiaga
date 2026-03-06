import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_dto.g.dart';

@JsonSerializable()
class OrderDto {
  final String id;
  @JsonKey(name: 'pickup_address')
  final String pickupAddress;
  @JsonKey(name: 'delivery_address')
  final String deliveryAddress;
  @JsonKey(name: 'pickup_lat')
  final double pickupLat;
  @JsonKey(name: 'pickup_lng')
  final double pickupLng;
  @JsonKey(name: 'delivery_lat')
  final double deliveryLat;
  @JsonKey(name: 'delivery_lng')
  final double deliveryLng;
  final double price;
  final double distance;
  final String status;
  @JsonKey(name: 'sender_name')
  final String senderName;
  @JsonKey(name: 'sender_phone')
  final String senderPhone;
  @JsonKey(name: 'receiver_name')
  final String receiverName;
  @JsonKey(name: 'receiver_phone')
  final String receiverPhone;
  @JsonKey(name: 'package_description')
  final String packageDescription;
  @JsonKey(name: 'package_count')
  final int packageCount;
  @JsonKey(name: 'package_weight')
  final double packageWeight;
  @JsonKey(name: 'store_pickup_name')
  final String storePickupName;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'accepted_at')
  final String? acceptedAt;
  @JsonKey(name: 'completed_at')
  final String? completedAt;

  OrderDto({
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

  factory OrderDto.fromJson(Map<String, dynamic> json) =>
      _$OrderDtoFromJson(json);

  factory OrderDto.fromHistoryJson(Map<String, dynamic> json) {
    final order = _asMap(json['order']);
    final source = order ?? json;

    return OrderDto(
      id: _string(json['order_id']) ??
          _string(source['id']) ??
          _string(json['id']) ??
          _string(json['assignment_id']) ??
          _string(json['assignmentId']) ??
          '',
      pickupAddress: _string(source['pickup_address']) ??
          _string(source['pickupAddress']) ??
          _string(source['pickup_location']) ??
          '-',
      deliveryAddress: _string(source['delivery_address']) ??
          _string(source['deliveryAddress']) ??
          _string(source['destination_address']) ??
          '-',
      pickupLat:
          _double(source['pickup_lat']) ?? _double(source['pickupLat']) ?? 0,
      pickupLng:
          _double(source['pickup_lng']) ?? _double(source['pickupLng']) ?? 0,
      deliveryLat: _double(source['delivery_lat']) ??
          _double(source['deliveryLat']) ??
          0,
      deliveryLng: _double(source['delivery_lng']) ??
          _double(source['deliveryLng']) ??
          0,
      price: _double(json['driver_earning']) ??
          _double(json['earning']) ??
          _double(json['fee']) ??
          _double(source['price']) ??
          _double(source['delivery_fee']) ??
          0,
      distance:
          _double(source['distance']) ?? _double(source['distance_km']) ?? 0,
      status: _normalizeStatus(
          _string(json['status']) ?? _string(source['status']) ?? 'pending'),
      senderName: _string(source['sender_name']) ??
          _string(source['senderName']) ??
          _string(source['customer_name']) ??
          '-',
      senderPhone: _string(source['sender_phone']) ??
          _string(source['senderPhone']) ??
          '-',
      receiverName: _string(source['receiver_name']) ??
          _string(source['receiverName']) ??
          '-',
      receiverPhone: _string(source['receiver_phone']) ??
          _string(source['receiverPhone']) ??
          '-',
      packageDescription: _string(source['package_description']) ??
          _string(source['packageDescription']) ??
          _string(source['notes']) ??
          '-',
      packageCount:
          _int(source['package_count']) ?? _int(source['packageCount']) ?? 1,
      packageWeight: _double(source['package_weight']) ??
          _double(source['packageWeight']) ??
          0,
      storePickupName: _string(source['store_pickup_name']) ??
          _string(source['storePickupName']) ??
          _string(source['store_name']) ??
          '-',
      createdAt: _timestamp(source, [
            'created_at',
            'createdAt',
            'assigned_at',
            'assignedAt',
          ]) ??
          DateTime.now().toIso8601String(),
      acceptedAt: _timestamp(json, ['accepted_at', 'acceptedAt']) ??
          _timestamp(source, ['accepted_at', 'acceptedAt']),
      completedAt: _timestamp(json, ['completed_at', 'completedAt']) ??
          _timestamp(source,
              ['completed_at', 'completedAt', 'delivered_at', 'deliveredAt']),
    );
  }

  Order toEntity() {
    final createdAtValue = _parseDateTime(createdAt) ?? DateTime.now();
    final acceptedAtValue = _parseDateTime(acceptedAt);
    final completedAtValue = _parseDateTime(completedAt);

    return Order(
      id: id,
      pickupAddress: pickupAddress,
      deliveryAddress: deliveryAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      deliveryLat: deliveryLat,
      deliveryLng: deliveryLng,
      price: price,
      distance: distance,
      status: DeliveryStatus.values.firstWhere((e) => e.name == status,
          orElse: () => DeliveryStatus.pending),
      senderName: senderName,
      senderPhone: senderPhone,
      receiverName: receiverName,
      receiverPhone: receiverPhone,
      packageDescription: packageDescription,
      packageCount: packageCount,
      packageWeight: packageWeight,
      storePickupName: storePickupName,
      createdAt: createdAtValue,
      acceptedAt: acceptedAtValue,
      completedAt: completedAtValue,
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

String? _string(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double? _double(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _int(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

String? _timestamp(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    final value = _string(source[key]);
    if (value != null) return value;
  }
  return null;
}

String _normalizeStatus(String status) {
  final normalized = status.trim().toLowerCase();
  switch (normalized) {
    case 'assigned':
      return 'pending';
    case 'accepted_by_driver':
      return 'accepted';
    case 'picking_up':
      return 'pickup';
    case 'picked_up':
    case 'in_transit':
    case 'on_delivery':
      return 'delivering';
    case 'delivered':
    case 'completed_successfully':
      return 'completed';
    case 'failed':
    case 'rejected':
    case 'expired':
    case 'unassigned':
      return 'cancelled';
    default:
      return normalized;
  }
}

DateTime? _parseDateTime(String? value) {
  if (value == null) return null;
  return DateTime.tryParse(value);
}

@JsonSerializable()
class UpdateOrderStatusRequest {
  final String status;
  final String? failureReason;

  UpdateOrderStatusRequest({required this.status, this.failureReason});

  factory UpdateOrderStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateOrderStatusRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateOrderStatusRequestToJson(this);
}
