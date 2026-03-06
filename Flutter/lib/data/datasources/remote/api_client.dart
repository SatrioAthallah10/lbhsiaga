import 'package:dio/dio.dart';
import 'package:driver_delivery_app/core/network/dio_client.dart';
import 'package:driver_delivery_app/data/models/remote/auth_dto.dart';
import 'package:driver_delivery_app/data/models/remote/driver_dto.dart';
import 'package:driver_delivery_app/data/models/remote/level_dto.dart';
import 'package:driver_delivery_app/data/models/remote/notification_dto.dart';
import 'package:driver_delivery_app/data/models/remote/order_dto.dart';
import 'package:driver_delivery_app/data/datasources/remote/websocket_client.dart';
import 'package:driver_delivery_app/core/network/network_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @POST('/auth/login')
  Future<AuthResponseDto> login(@Body() LoginRequestDto request);

  @POST('/auth/register')
  Future<dynamic> registerAccount(@Body() RegisterAccountRequestDto request);

  @POST('/delivery/driver/register')
  Future<dynamic> registerDriver(@Body() DriverRegisterRequestDto request);

  @POST('/levels')
  Future<dynamic> createLevel(@Body() CreateLevelRequestDto request);

  @GET('/levels')
  Future<dynamic> getLevels();

  @GET('/levels/list')
  Future<LevelListResponseDto> getLevelsList({
    @Query('page') int page = 1,
    @Query('limit') int limit = 50,
    @Query('search') String? search,
    @Query('sortBy') String? sortBy,
    @Query('sortOrder') String? sortOrder,
  });

  @GET('/levels/{id}')
  Future<dynamic> getLevelById(@Path('id') String id);

  @PUT('/levels/{id}')
  Future<dynamic> updateLevel(
    @Path('id') String id,
    @Body() UpdateLevelRequestDto request,
  );

  @DELETE('/levels/{id}')
  Future<dynamic> deleteLevel(@Path('id') String id);

  @GET('/delivery/driver/profile')
  Future<DriverProfileResponseDto> getProfile();

  @PUT('/delivery/driver/profile')
  Future<DriverProfileResponseDto> updateDriverProfile(
    @Body() DriverRegisterRequestDto request,
  );

  @POST('/delivery/driver/online')
  Future<void> setDriverOnline();

  @POST('/delivery/driver/offline')
  Future<void> setDriverOffline();

  @POST('/delivery/driver/location')
  Future<void> updateLocation(@Body() Map<String, double> location);

  @POST('/delivery/driver/register')
  Future<DriverProfileResponseDto> registerVehicle(
    @Body() VehicleRegistrationRequestDto request,
  );

  @GET('/orders/active')
  Future<OrderDto?> getActiveOrder();

  @GET('/api/delivery/assignments/active')
  Future<dynamic> getActiveAssignment();

  @GET('/orders/history')
  Future<List<OrderDto>> getOrderHistory();

  @POST('/api/notifications')
  Future<dynamic> createNotification(
      @Body() CreateNotificationRequestDto request);

  @POST('/api/notifications/')
  Future<dynamic> createNotificationWithSlash(
      @Body() CreateNotificationRequestDto request);

  @POST('/notifications')
  Future<dynamic> createNotificationNoApi(
      @Body() CreateNotificationRequestDto request);

  @POST('/notifications/')
  Future<dynamic> createNotificationNoApiWithSlash(
      @Body() CreateNotificationRequestDto request);

  @GET('/api/notifications')
  Future<dynamic> getNotifications();

  @GET('/api/notifications/')
  Future<dynamic> getNotificationsWithSlash();

  @GET('/notifications')
  Future<dynamic> getNotificationsNoApi();

  @GET('/notifications/')
  Future<dynamic> getNotificationsNoApiWithSlash();

  @PATCH('/api/notifications/{id}/read')
  Future<dynamic> markNotificationAsRead(@Path('id') String id);

  @DELETE('/api/notifications/{id}')
  Future<void> deleteNotification(@Path('id') String id);

  @GET('/api/delivery/assignments/history')
  Future<dynamic> getDeliveryAssignmentHistory({
    @Query('page') int page = 1,
    @Query('limit') int limit = 50,
    @Query('status') String? status,
  });

  @POST('/api/delivery/assignments/{id}/accept')
  Future<dynamic> acceptDeliveryAssignment(@Path('id') String assignmentId);

  @POST('/api/delivery/assignments/{id}/reject')
  Future<void> rejectDeliveryAssignment(@Path('id') String assignmentId);

  @PUT('/api/delivery/assignments/{id}/status')
  Future<void> updateOrderStatus(
    @Path('id') String orderId,
    @Body() UpdateOrderStatusRequest request,
  );

  @GET('/api/delivery/assignments/{id}')
  Future<dynamic> getAssignmentById(@Path('id') String id);

  @GET('/api/delivery/assignments/order/{orderId}')
  Future<dynamic> getAssignmentByOrderId(@Path('orderId') String orderId);

  @GET('/regions/countries')
  Future<dynamic> getCountries();

  @GET('/regions/provinces')
  Future<dynamic> getProvinces(@Query('countryId') String? countryId);

  @GET('/regions/districts')
  Future<dynamic> getDistricts(@Query('provinceId') String provinceId);

  @GET('/regions/subdistricts')
  Future<dynamic> getSubdistricts(@Query('districtId') String districtId);
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = ref.watch(dioClientProvider);
  return ApiClient(dio);
});

final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  return WebSocketClient(NetworkConfig.baseUrl);
});
