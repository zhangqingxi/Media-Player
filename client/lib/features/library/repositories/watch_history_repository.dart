import '../../../core/network/api_client.dart';
import '../models/watch_history.dart';

class WatchHistoryRepository {
  final ApiClient _apiClient;

  WatchHistoryRepository(this._apiClient);

  /// 获取播放历史列表
  Future<WatchHistoryListResponse> getWatchHistory({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.dio.get(
      '/watch-history',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
      },
    );
    return WatchHistoryListResponse.fromJson(response.data);
  }

  /// 保存播放进度
  Future<void> saveProgress({
    required String movieId,
    required int progress,
    required int duration,
  }) async {
    await _apiClient.dio.post(
      '/watch-history',
      data: {
        'movie_id': movieId,
        'progress': progress,
        'duration': duration,
      },
    );
  }

  /// 删除播放历史
  Future<void> deleteHistory(String id) async {
    await _apiClient.dio.delete('/watch-history/$id');
  }
}
