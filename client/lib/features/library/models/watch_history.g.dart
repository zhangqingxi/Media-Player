// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WatchHistory _$WatchHistoryFromJson(Map<String, dynamic> json) => WatchHistory(
      id: json['id'] as String,
      movie: Movie.fromJson(json['movie'] as Map<String, dynamic>),
      progress: (json['progress'] as num).toInt(),
      duration: (json['duration'] as num).toInt(),
      progressPercent: (json['progress_percent'] as num).toDouble(),
      lastWatchedAt: DateTime.parse(json['last_watched_at'] as String),
    );

Map<String, dynamic> _$WatchHistoryToJson(WatchHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'movie': instance.movie,
      'progress': instance.progress,
      'duration': instance.duration,
      'progress_percent': instance.progressPercent,
      'last_watched_at': instance.lastWatchedAt.toIso8601String(),
    };

WatchHistoryListResponse _$WatchHistoryListResponseFromJson(
        Map<String, dynamic> json) =>
    WatchHistoryListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => WatchHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['page_size'] as num).toInt(),
    );

Map<String, dynamic> _$WatchHistoryListResponseToJson(
        WatchHistoryListResponse instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
      'page': instance.page,
      'page_size': instance.pageSize,
    };
