// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionDto _$RegionDtoFromJson(Map<String, dynamic> json) => RegionDto(
      id: json['id'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$RegionDtoToJson(RegionDto instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };

RegionListResponseDto _$RegionListResponseDtoFromJson(
        Map<String, dynamic> json) =>
    RegionListResponseDto(
      success: json['success'] as bool,
      statusCode: (json['statusCode'] as num).toInt(),
      message: json['message'] as String,
      data: (json['data'] as List<dynamic>)
          .map((e) => RegionDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RegionListResponseDtoToJson(
        RegionListResponseDto instance) =>
    <String, dynamic>{
      'success': instance.success,
      'statusCode': instance.statusCode,
      'message': instance.message,
      'data': instance.data,
    };
