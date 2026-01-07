import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/scan_path.dart';

final scanPathProvider = StateNotifierProvider.family<ScanPathNotifier, AsyncValue<List<ScanPath>>, String>(
  (ref, storageSourceId) {
    return ScanPathNotifier(ref.read(dioClientProvider), storageSourceId);
  },
);

class ScanPathNotifier extends StateNotifier<AsyncValue<List<ScanPath>>> {
  final Dio dio;
  final String storageSourceId;

  ScanPathNotifier(this.dio, this.storageSourceId) : super(const AsyncValue.loading()) {
    loadScanPaths();
  }

  Future<void> loadScanPaths() async {
    state = const AsyncValue.loading();
    try {
      final response = await dio.get(
        '/scan-paths',
        queryParameters: {'storage_source_id': storageSourceId},
      );
      final paths = (response.data as List)
          .map((json) => ScanPath.fromJson(json))
          .toList();
      state = AsyncValue.data(paths);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addScanPath(String path) async {
    try {
      await dio.post('/scan-paths', data: {
        'storage_source_id': storageSourceId,
        'path': path,
      });
      await loadScanPaths();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleActive(String id, bool isActive) async {
    try {
      await dio.put('/scan-paths/$id', data: {
        'is_active': isActive,
      });
      await loadScanPaths();
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteScanPath(String id) async {
    try {
      final response = await dio.delete('/scan-paths/$id');
      await loadScanPaths();
      return response.data['deleted_movies_count'] ?? 0;
    } catch (e) {
      rethrow;
    }
  }
}
