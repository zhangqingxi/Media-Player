import 'package:json_annotation/json_annotation.dart';

part 'movie_model.g.dart';

/// 电影模型
@JsonSerializable()
class MovieModel {
  final String id;
  final String title;
  @JsonKey(name: 'original_title')
  final String? originalTitle;
  final int? year;
  final String? overview;
  final String? tagline;
  final int? runtime;
  final double? rating;
  @JsonKey(name: 'vote_count')
  final int? voteCount;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  final List<String>? genres;
  final List<String>? directors;
  final List<String>? actors;
  @JsonKey(name: 'is_scraped')
  final bool isScraped;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  MovieModel({
    required this.id,
    required this.title,
    this.originalTitle,
    this.year,
    this.overview,
    this.tagline,
    this.runtime,
    this.rating,
    this.voteCount,
    this.posterPath,
    this.backdropPath,
    this.genres,
    this.directors,
    this.actors,
    required this.isScraped,
    required this.createdAt,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) =>
      _$MovieModelFromJson(json);

  Map<String, dynamic> toJson() => _$MovieModelToJson(this);

  /// 获取评分文本
  String get ratingText {
    if (rating == null) return '暂无评分';
    return rating!.toStringAsFixed(1);
  }

  /// 获取时长文本
  String get runtimeText {
    if (runtime == null) return '未知';
    final hours = runtime! ~/ 60;
    final minutes = runtime! % 60;
    if (hours > 0) {
      return '${hours}小时${minutes}分钟';
    }
    return '$minutes分钟';
  }

  /// 获取类型文本
  String get genresText {
    if (genres == null || genres!.isEmpty) return '未知';
    return genres!.join(' / ');
  }
}

/// 电影列表响应
@JsonSerializable()
class MovieListResponse {
  final List<MovieModel> movies;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  MovieListResponse({
    required this.movies,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory MovieListResponse.fromJson(Map<String, dynamic> json) =>
      _$MovieListResponseFromJson(json);

  bool get hasMore => movies.length < total;
}
