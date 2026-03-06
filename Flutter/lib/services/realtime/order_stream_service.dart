import 'dart:async';
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';

/// Mock real-time order stream service.
/// Simulates backend sending new delivery orders via WebSocket/SSE.
/// Generates a new order every [minInterval]–[maxInterval] seconds.
class OrderStreamService {
  static const int _minInterval = 20;
  static const int _maxInterval = 40;
  static const _uuid = Uuid();
  static final _random = Random();

  final _controller = StreamController<Order>.broadcast();
  Timer? _timer;
  bool _isRunning = false;

  Stream<Order> get stream => _controller.stream;

  /// Start emitting mock incoming orders (only when driver is online)
  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _scheduleNext();
  }

  /// Stop the stream (when driver goes offline)
  void stop() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _controller.close();
  }

  void _scheduleNext() {
    if (!_isRunning) return;
    final delaySeconds =
        _minInterval + _random.nextInt(_maxInterval - _minInterval);
    _timer = Timer(Duration(seconds: delaySeconds), () {
      if (!_isRunning || _controller.isClosed) return;
      simulateOrder();
      _scheduleNext();
    });
  }

  void simulateOrder() {
    if (_controller.isClosed) return;
    _controller.add(_generateMockOrder());
  }

  Order _generateMockOrder() {
    final pickup = _pickupLocations[_random.nextInt(_pickupLocations.length)];
    final delivery =
        _deliveryLocations[_random.nextInt(_deliveryLocations.length)];
    final sender = _senderNames[_random.nextInt(_senderNames.length)];
    final receiver = _receiverNames[_random.nextInt(_receiverNames.length)];
    final pkg =
        _packageDescriptions[_random.nextInt(_packageDescriptions.length)];
    final price = 8.0 + _random.nextDouble() * 22.0;
    final distance = 1.5 + _random.nextDouble() * 12.0;

    return Order(
      id: 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}',
      pickupAddress: pickup['address']!,
      deliveryAddress: delivery['address']!,
      pickupLat: double.parse(pickup['lat']!),
      pickupLng: double.parse(pickup['lng']!),
      deliveryLat: double.parse(delivery['lat']!),
      deliveryLng: double.parse(delivery['lng']!),
      price: double.parse(price.toStringAsFixed(2)),
      distance: double.parse(distance.toStringAsFixed(1)),
      status: DeliveryStatus.pending,
      senderName: sender,
      senderPhone: _randomPhone(),
      receiverName: receiver,
      receiverPhone: _randomPhone(),
      packageDescription: pkg['desc']!,
      packageCount: 1 + _random.nextInt(3),
      packageWeight: 0.5 + _random.nextDouble() * 9.5,
      storePickupName: pickup['name']!,
      createdAt: DateTime.now(),
    );
  }

  String _randomPhone() {
    return '+1 (${500 + _random.nextInt(499)}) '
        '${100 + _random.nextInt(899)}-${1000 + _random.nextInt(8999)}';
  }

  static const _pickupLocations = [
    {
      'name': 'Whole Foods Market',
      'address': '123 Logistics Way, North Industrial Park',
      'lat': '-6.2100',
      'lng': '106.8450'
    },
    {
      'name': 'Amazon Warehouse',
      'address': '456 Fulfillment Ave, East Commerce District',
      'lat': '-6.1950',
      'lng': '106.8620'
    },
    {
      'name': 'FedEx Hub',
      'address': '789 Express Blvd, South Shipping Zone',
      'lat': '-6.2250',
      'lng': '106.8350'
    },
    {
      'name': 'Tokopedia Warehouse',
      'address': '321 E-Commerce St, Tech Park',
      'lat': '-6.2000',
      'lng': '106.8550'
    },
    {
      'name': 'Shopee Fulfillment',
      'address': '654 Marketplace Rd, North District',
      'lat': '-6.1900',
      'lng': '106.8480'
    },
  ];

  static const _deliveryLocations = [
    {
      'address': '12 Jl. Sudirman No. 5, Menteng, Jakarta Pusat',
      'lat': '-6.2050',
      'lng': '106.8200'
    },
    {
      'address': '87 Jl. Thamrin Unit 3B, Tanah Abang, Jakarta',
      'lat': '-6.2150',
      'lng': '106.8300'
    },
    {
      'address': '45 Jl. Gatot Subroto Block C, Senayan',
      'lat': '-6.2350',
      'lng': '106.8100'
    },
    {
      'address': '230 Perumahan Harmoni, Blok D/12, Kemayoran',
      'lat': '-6.1700',
      'lng': '106.8600'
    },
    {
      'address': '9 Jl. Kebon Jeruk Raya, Kebun Jeruk',
      'lat': '-6.2000',
      'lng': '106.7700'
    },
    {
      'address': '18 Komplek Pondok Indah, Blok A/22',
      'lat': '-6.2700',
      'lng': '106.7900'
    },
  ];

  static const _senderNames = [
    'Sarah Jenkins',
    'Michael Torres',
    'Lisa Chen',
    'David Park',
    'Emma Wilson',
    'James Rodriguez',
    'Olivia Brown',
    'Liam Johnson',
  ];

  static const _receiverNames = [
    'Budi Santoso',
    'Rina Kusuma',
    'Ahmad Fauzi',
    'Dewi Rahayu',
    'Siti Nurbaya',
    'Hendra Wijaya',
    'Maya Sari',
    'Rizki Pratama',
  ];

  static const _packageDescriptions = [
    {'desc': 'Electronics - Fragile (Handle with Care)'},
    {'desc': 'Clothing & Accessories • 2 Items'},
    {'desc': 'Food Package - Keep Upright'},
    {'desc': 'Documents & Books'},
    {'desc': 'Beauty & Personal Care'},
    {'desc': 'Home & Kitchen Appliance'},
    {'desc': 'Sports Equipment - Heavy'},
  ];
}
