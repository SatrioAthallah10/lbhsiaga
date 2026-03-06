// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LevelDto _$LevelDtoFromJson(Map<String, dynamic> json) => LevelDto(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      rank: (json['rank'] as num).toInt(),
      parentLevelId: json['parentLevelId'] as String?,
      geographyScope: json['geographyScope'] as String,
      isActive: json['isActive'] as bool,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$LevelDtoToJson(LevelDto instance) => <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'rank': instance.rank,
      'parentLevelId': instance.parentLevelId,
      'geographyScope': instance.geographyScope,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

LevelListDataDto _$LevelListDataDtoFromJson(Map<String, dynamic> json) =>
    LevelListDataDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => LevelDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
    );

Map<String, dynamic> _$LevelListDataDtoToJson(LevelListDataDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
    };

LevelListResponseDto _$LevelListResponseDtoFromJson(
        Map<String, dynamic> json) =>
    LevelListResponseDto(
      success: json['success'] as bool,
      statusCode: (json['statusCode'] as num).toInt(),
      message: json['message'] as String,
      data: LevelListDataDto.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LevelListResponseDtoToJson(
        LevelListResponseDto instance) =>
    <String, dynamic>{
      'success': instance.success,
      'statusCode': instance.statusCode,
      'message': instance.message,
      'data': instance.data,
    };

Map<String, dynamic> _$CreateLevelRequestDtoToJson(
        CreateLevelRequestDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'parentLevelId': instance.parentLevelId,
      'geographyScope': instance.geographyScope,
      'isActive': instance.isActive,
    };

Map<String, dynamic> _$UpdateLevelRequestDtoToJson(
        UpdateLevelRequestDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'parentLevelId': instance.parentLevelId,
      'geographyScope': instance.geographyScope,
      'isActive': instance.isActive,
    };
