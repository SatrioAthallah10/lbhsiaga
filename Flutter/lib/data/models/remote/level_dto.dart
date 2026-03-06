import 'package:driver_delivery_app/domain/entities/level.dart';
import 'package:json_annotation/json_annotation.dart';

part 'level_dto.g.dart';

@JsonSerializable()
class LevelDto {
  final String id;
  final String code;
  final String name;
  final int rank;
  final String? parentLevelId;
  final String geographyScope;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LevelDto({
    required this.id,
    required this.code,
    required this.name,
    required this.rank,
    required this.parentLevelId,
    required this.geographyScope,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory LevelDto.fromJson(Map<String, dynamic> json) =>
      _$LevelDtoFromJson(json);

  Level toEntity() {
    return Level(
      id: id,
      code: code,
      name: name,
      rank: rank,
      parentLevelId: parentLevelId,
      geographyScope: geographyScope,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

@JsonSerializable()
class LevelListDataDto {
  final List<LevelDto> items;
  final int total;

  LevelListDataDto({
    required this.items,
    required this.total,
  });

  factory LevelListDataDto.fromJson(Map<String, dynamic> json) =>
      _$LevelListDataDtoFromJson(json);
}

@JsonSerializable()
class LevelListResponseDto {
  final bool success;
  final int statusCode;
  final String message;
  final LevelListDataDto data;

  LevelListResponseDto({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory LevelListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$LevelListResponseDtoFromJson(json);
}

@JsonSerializable(createFactory: false)
class CreateLevelRequestDto {
  final String name;
  final String? parentLevelId;
  final String geographyScope;
  final bool isActive;

  CreateLevelRequestDto({
    required this.name,
    required this.parentLevelId,
    required this.geographyScope,
    required this.isActive,
  });

  Map<String, dynamic> toJson() => _$CreateLevelRequestDtoToJson(this);
}

@JsonSerializable(createFactory: false)
class UpdateLevelRequestDto {
  final String name;
  final String? parentLevelId;
  final String geographyScope;
  final bool isActive;

  UpdateLevelRequestDto({
    required this.name,
    required this.parentLevelId,
    required this.geographyScope,
    required this.isActive,
  });

  Map<String, dynamic> toJson() => _$UpdateLevelRequestDtoToJson(this);
}
