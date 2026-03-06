import 'package:driver_delivery_app/domain/entities/region.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_dto.g.dart';

@JsonSerializable()
class RegionDto {
  final String id;
  final String name;

  RegionDto({
    required this.id,
    required this.name,
  });

  factory RegionDto.fromJson(Map<String, dynamic> json) =>
      _$RegionDtoFromJson(json);

  Region toEntity() {
    return Region(
      id: id,
      name: name,
    );
  }
}

@JsonSerializable()
class RegionListResponseDto {
  final bool success;
  final int statusCode;
  final String message;
  final List<RegionDto> data;

  RegionListResponseDto({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory RegionListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$RegionListResponseDtoFromJson(json);
}
