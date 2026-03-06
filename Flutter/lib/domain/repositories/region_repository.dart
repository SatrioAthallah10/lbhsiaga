import 'package:driver_delivery_app/domain/entities/region.dart';

abstract class RegionRepository {
  Future<List<Region>> getCountries();
  Future<List<Region>> getProvinces({String? countryId});
  Future<List<Region>> getDistricts(String provinceId);
  Future<List<Region>> getSubdistricts(String districtId);
}
