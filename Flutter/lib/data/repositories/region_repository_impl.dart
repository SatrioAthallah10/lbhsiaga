import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/remote/region_dto.dart';
import 'package:driver_delivery_app/domain/entities/region.dart';
import 'package:driver_delivery_app/domain/repositories/region_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegionRepositoryImpl implements RegionRepository {
  final ApiClient apiClient;

  RegionRepositoryImpl({required this.apiClient});

  @override
  Future<List<Region>> getCountries() async {
    final response = await apiClient.getCountries();
    return _mapResponse(response);
  }

  @override
  Future<List<Region>> getProvinces({String? countryId}) async {
    final response = await apiClient.getProvinces(countryId);
    return _mapResponse(response);
  }

  @override
  Future<List<Region>> getDistricts(String provinceId) async {
    final response = await apiClient.getDistricts(provinceId);
    return _mapResponse(response);
  }

  @override
  Future<List<Region>> getSubdistricts(String districtId) async {
    final response = await apiClient.getSubdistricts(districtId);
    return _mapResponse(response);
  }

  List<Region> _mapResponse(dynamic response) {
    try {
      if (response is Map<String, dynamic>) {
        final data = response['data'];

        // Case 1: "data" is a List
        if (data is List) {
          return data
              .map((item) =>
                  RegionDto.fromJson(item as Map<String, dynamic>).toEntity())
              .toList();
        }

        // Case 2: "data" is an object containing "items"
        if (data is Map<String, dynamic> && data['items'] is List) {
          final items = data['items'] as List;
          return items
              .map((item) =>
                  RegionDto.fromJson(item as Map<String, dynamic>).toEntity())
              .toList();
        }

        // Case 3: Response itself contains "items" (rare but possible)
        if (response['items'] is List) {
          final items = response['items'] as List;
          return items
              .map((item) =>
                  RegionDto.fromJson(item as Map<String, dynamic>).toEntity())
              .toList();
        }
      } else if (response is List) {
        // Case 4: Response is a direct List
        return response
            .map((item) =>
                RegionDto.fromJson(item as Map<String, dynamic>).toEntity())
            .toList();
      }
    } catch (e) {
      throw Exception('Failed to parse region data: $e');
    }
    throw Exception('Unrecognized region response format');
  }
}

final regionRepositoryProvider = Provider<RegionRepository>((ref) {
  return RegionRepositoryImpl(apiClient: ref.watch(apiClientProvider));
});
