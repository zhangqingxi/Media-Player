import 'package:json_annotation/json_annotation.dart';

part 'movie.g.dart';

@JsonSerializable()
class Movie {
  final String id;
  final String title;
  @JsonKey(name: 'original_title')
  final String? originalTitle;
  final int? year;
  final String? overview;
  final double? rating;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'is_scraped')
  final bool isScraped;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  Movie({
    required this.id,
    required this.title,
    this.originalTitle,
    this.year,
    this.overview,
    this.rating,
    this.posterPath,
    this.backdropPath,
    required this.isScraped,
    required this.createdAt,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);
  Map<String, dynamic> toJson() => _$MovieToJson(this);

  String get displayTitle => title;
  String get displayYear => year?.toString() ?? '未知';
  String get displayRating => rating != null ? rating!.toStringAsFixed(1) : '暂无评分';
  
  String? get fullPosterUrl {
    if (posterPath == null) return null;
    // TMDB 图片 URL
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }
  
  String? get fullBackdropUrl {
    if (backdropPath == null) return null;
    return 'https://image.tmdb.org/t/p/original$backdropPath';
  }
}

@JsonSerializable()
class MovieListResponse {
  final List<Movie> movies;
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
  Map<String, dynamic> toJson() => _$MovieListResponseToJson(this);

  bool get hasMore => page * pageSize < total;
}
