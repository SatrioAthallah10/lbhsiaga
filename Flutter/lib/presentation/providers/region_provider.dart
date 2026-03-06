import 'package:driver_delivery_app/data/repositories/region_repository_impl.dart';
import 'package:driver_delivery_app/domain/entities/region.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Countries
class CountryListNotifier extends StateNotifier<AsyncValue<List<Region>>> {
  final Ref ref;

  CountryListNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchCountries();
  }

  Future<void> fetchCountries() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(regionRepositoryProvider);
      final countries = await repo.getCountries();
      state = AsyncValue.data(countries);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final countryListProvider =
    StateNotifierProvider<CountryListNotifier, AsyncValue<List<Region>>>((ref) {
  return CountryListNotifier(ref);
});

// Provinces
class ProvinceListNotifier extends StateNotifier<AsyncValue<List<Region>>> {
  final Ref ref;

  ProvinceListNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> fetchProvinces([String? countryId]) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(regionRepositoryProvider);
      final provinces = await repo.getProvinces(countryId: countryId);
      state = AsyncValue.data(provinces);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

final provinceListProvider =
    StateNotifierProvider<ProvinceListNotifier, AsyncValue<List<Region>>>(
        (ref) {
  return ProvinceListNotifier(ref);
});

// Districts
class DistrictListNotifier extends StateNotifier<AsyncValue<List<Region>>> {
  final Ref ref;

  DistrictListNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> fetchDistricts(String provinceId) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(regionRepositoryProvider);
      final districts = await repo.getDistricts(provinceId);
      state = AsyncValue.data(districts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

final districtListProvider =
    StateNotifierProvider<DistrictListNotifier, AsyncValue<List<Region>>>(
        (ref) {
  return DistrictListNotifier(ref);
});

// Subdistricts
class SubdistrictListNotifier extends StateNotifier<AsyncValue<List<Region>>> {
  final Ref ref;

  SubdistrictListNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> fetchSubdistricts(String districtId) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(regionRepositoryProvider);
      final subdistricts = await repo.getSubdistricts(districtId);
      state = AsyncValue.data(subdistricts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}

final subdistrictListProvider =
    StateNotifierProvider<SubdistrictListNotifier, AsyncValue<List<Region>>>(
        (ref) {
  return SubdistrictListNotifier(ref);
});
