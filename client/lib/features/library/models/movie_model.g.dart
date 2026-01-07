// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieModel _$MovieModelFromJson(Map<String, dynamic> json) => MovieModel(
      id: json['id'] as String,
      title: json['title'] as String,
      originalTitle: json['original_title'] as String?,
      year: (json['year'] as num?)?.toInt(),
      overview: json['overview'] as String?,
      tagline: json['tagline'] as String?,
      runtime: (json['runtime'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      genres:
          (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList(),
      directors: (json['directors'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      actors:
          (json['actors'] as List<dynamic>?)?.map((e) => e as String).toList(),
      isScraped: json['is_scraped'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$MovieModelToJson(MovieModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'original_title': instance.originalTitle,
      'year': instance.year,
      'overview': instance.overview,
      'tagline': instance.tagline,
      'runtime': instance.runtime,
      'rating': instance.rating,
      'vote_count': instance.voteCount,
      'poster_path': instance.posterPath,
      'backdrop_path': instance.backdropPath,
      'genres': instance.genres,
      'directors': instance.directors,
      'actors': instance.actors,
      'is_scraped': instance.isScraped,
      'created_at': instance.createdAt.toIso8601String(),
    };

MovieListResponse _$MovieListResponseFromJson(Map<String, dynamic> json) =>
    MovieListResponse(
      movies: (json['movies'] as List<dynamic>)
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['page_size'] as num).toInt(),
    );

Map<String, dynamic> _$MovieListResponseToJson(MovieListResponse instance) =>
    <String, dynamic>{
      'movies': instance.movies,
      'total': instance.total,
      'page': instance.page,
      'page_size': instance.pageSize,
    };
