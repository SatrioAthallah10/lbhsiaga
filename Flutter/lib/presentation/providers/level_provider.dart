import 'package:driver_delivery_app/data/repositories/level_repository_impl.dart';
import 'package:driver_delivery_app/domain/entities/level.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LevelListNotifier extends StateNotifier<AsyncValue<List<Level>>> {
  final Ref ref;

  LevelListNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchLevels();
  }

  Future<void> fetchLevels() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(levelRepositoryProvider);
      final levels = await repo.getLevelList(limit: 100);
      state = AsyncValue.data(levels.where((level) => level.isActive).toList());
    } on DioException catch (error, stackTrace) {
      state = AsyncValue.error(Exception(_mapDioError(error)), stackTrace);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  String _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection to API timed out. Make sure backend is running and API_BASE_URL is correct.';
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond while loading levels. Please retry.';
      case DioExceptionType.connectionError:
        return 'Cannot reach API server. Check emulator/device network and backend host.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          return 'Failed to load levels (HTTP $statusCode).';
        }
        return 'Server returned an invalid response while loading levels.';
      case DioExceptionType.badCertificate:
        return 'TLS certificate validation failed for API connection.';
      case DioExceptionType.cancel:
        return 'Level request was cancelled. Please retry.';
      case DioExceptionType.unknown:
        return error.message ?? 'Unknown network error while loading levels.';
    }
  }
}

final levelListProvider =
    StateNotifierProvider<LevelListNotifier, AsyncValue<List<Level>>>((ref) {
  return LevelListNotifier(ref);
});
