import 'package:driver_delivery_app/domain/entities/level.dart';

abstract class LevelRepository {
  Future<List<Level>> getLevelList({
    int page,
    int limit,
    String? search,
    String? sortBy,
    String? sortOrder,
  });

  Future<Map<String, dynamic>> getAllLevels();

  Future<Map<String, dynamic>> getLevelById(String id);

  Future<Map<String, dynamic>> createLevel({
    required String name,
    String? parentLevelId,
    required String geographyScope,
    required bool isActive,
  });

  Future<Map<String, dynamic>> updateLevel({
    required String id,
    required String name,
    String? parentLevelId,
    required String geographyScope,
    required bool isActive,
  });

  Future<Map<String, dynamic>> deleteLevel(String id);
}
