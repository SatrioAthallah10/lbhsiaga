import 'package:driver_delivery_app/data/datasources/remote/api_client.dart';
import 'package:driver_delivery_app/data/models/remote/level_dto.dart';
import 'package:driver_delivery_app/domain/entities/level.dart';
import 'package:driver_delivery_app/domain/repositories/level_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LevelRepositoryImpl implements LevelRepository {
  final ApiClient apiClient;

  LevelRepositoryImpl({required this.apiClient});

  @override
  Future<List<Level>> getLevelList({
    int page = 1,
    int limit = 50,
    String? search,
    String? sortBy,
    String? sortOrder,
  }) async {
    final response = await apiClient.getLevelsList(
      page: page,
      limit: limit,
      search: search,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    return response.data.items.map((item) => item.toEntity()).toList();
  }

  @override
  Future<Map<String, dynamic>> getAllLevels() async {
    final response = await apiClient.getLevels();
    return _asMap(response);
  }

  @override
  Future<Map<String, dynamic>> getLevelById(String id) async {
    final response = await apiClient.getLevelById(id);
    return _asMap(response);
  }

  @override
  Future<Map<String, dynamic>> createLevel({
    required String name,
    String? parentLevelId,
    required String geographyScope,
    required bool isActive,
  }) async {
    final response = await apiClient.createLevel(
      CreateLevelRequestDto(
        name: name,
        parentLevelId: parentLevelId,
        geographyScope: geographyScope,
        isActive: isActive,
      ),
    );
    return _asMap(response);
  }

  @override
  Future<Map<String, dynamic>> updateLevel({
    required String id,
    required String name,
    String? parentLevelId,
    required String geographyScope,
    required bool isActive,
  }) async {
    final response = await apiClient.updateLevel(
      id,
      UpdateLevelRequestDto(
        name: name,
        parentLevelId: parentLevelId,
        geographyScope: geographyScope,
        isActive: isActive,
      ),
    );
    return _asMap(response);
  }

  @override
  Future<Map<String, dynamic>> deleteLevel(String id) async {
    final response = await apiClient.deleteLevel(id);
    return _asMap(response);
  }

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }
    throw const FormatException('Expected response to be a JSON object');
  }
}

final levelRepositoryProvider = Provider<LevelRepository>((ref) {
  return LevelRepositoryImpl(apiClient: ref.watch(apiClientProvider));
});
