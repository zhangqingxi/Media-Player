import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/storage_source.dart';

final storageSourceProvider = StateNotifierProvider<StorageSourceNotifier, AsyncValue<List<StorageSource>>>((ref) {
  return StorageSourceNotifier(ref.read(dioClientProvider));
});

class StorageSourceNotifier extends StateNotifier<AsyncValue<List<StorageSource>>> {
  final Dio dio;

  StorageSourceNotifier(this.dio) : super(const AsyncValue.loading()) {
    loadStorageSources();
  }

  Future<void> loadStorageSources() async {
    state = const AsyncValue.loading();
    try {
      final response = await dio.get('/storage-sources');
      final sources = (response.data as List)
          .map((json) => StorageSource.fromJson(json))
          .toList();
      state = AsyncValue.data(sources);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createStorageSource({
    required String name,
    required String storageType,
    required String config,
  }) async {
    try {
      await dio.post('/storage-sources', data: {
        'name': name,
        'storage_type': storageType,
        'config': config,
      });
      await loadStorageSources();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteStorageSource(String id) async {
    try {
      await dio.delete('/storage-sources/$id');
      await loadStorageSources();
    } catch (e) {
      rethrow;
    }
  }
}
