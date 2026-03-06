import 'package:driver_delivery_app/domain/entities/order.dart';

abstract class OrderRepository {
  Future<Order?> getActiveOrder();
  Future<List<Order>> getOrderHistory();
  Future<void> acceptDeliveryAssignment(String assignmentId);
  Future<void> rejectDeliveryAssignment(String assignmentId);
  Future<void> updateOrderStatus(String orderId, DeliveryStatus status);
  Future<void> saveOrderLocally(Order order);
  Future<Order?> getAssignmentById(String assignmentId);
  Future<Order?> getAssignmentByOrderId(String orderId);
}
