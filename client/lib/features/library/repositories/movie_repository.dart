import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/movie.dart';

class MovieRepository {
  final ApiClient _apiClient;

  MovieRepository(this._apiClient);

  /// 获取电影列表
  Future<MovieListResponse> getMovies({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.dio.get(
      '/movies',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
      },
    );
    return MovieListResponse.fromJson(response.data);
  }

  /// 获取最近添加的电影
  Future<List<Movie>> getRecentMovies({int limit = 10}) async {
    final response = await _apiClient.dio.get(
      '/movies',
      queryParameters: {
        'page': 1,
        'page_size': limit,
      },
    );
    final listResponse = MovieListResponse.fromJson(response.data);
    return listResponse.movies;
  }

  /// 获取电影详情
  Future<Movie> getMovieById(String id) async {
    final response = await _apiClient.dio.get('/movies/$id');
    return Movie.fromJson(response.data);
  }

  /// 搜索电影
  Future<List<Movie>> searchMovies(String query) async {
    final response = await _apiClient.dio.get(
      '/movies/search',
      queryParameters: {'q': query},
    );
    return (response.data['movies'] as List)
        .map((json) => Movie.fromJson(json))
        .toList();
  }

  /// 删除电影
  Future<void> deleteMovie(String id) async {
    await _apiClient.dio.delete('/movies/$id');
  }
}
