import 'package:json_annotation/json_annotation.dart';
import 'movie.dart';

part 'watch_history.g.dart';

@JsonSerializable()
class WatchHistory {
  final String id;
  final Movie movie;
  final int progress;
  final int duration;
  @JsonKey(name: 'progress_percent')
  final double progressPercent;
  @JsonKey(name: 'last_watched_at')
  final DateTime lastWatchedAt;

  WatchHistory({
    required this.id,
    required this.movie,
    required this.progress,
    required this.duration,
    required this.progressPercent,
    required this.lastWatchedAt,
  });

  factory WatchHistory.fromJson(Map<String, dynamic> json) =>
      _$WatchHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$WatchHistoryToJson(this);

  String get progressText {
    final progressMinutes = progress ~/ 60;
    final durationMinutes = duration ~/ 60;
    return '$progressMinutes / $durationMinutes 分钟';
  }

  String get progressPercentText => '${progressPercent.toStringAsFixed(0)}%';
}

@JsonSerializable()
class WatchHistoryListResponse {
  final List<WatchHistory> items;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  WatchHistoryListResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory WatchHistoryListResponse.fromJson(Map<String, dynamic> json) =>
      _$WatchHistoryListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$WatchHistoryListResponseToJson(this);

  bool get hasMore => page * pageSize < total;
}
