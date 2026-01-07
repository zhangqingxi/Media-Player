class ScanPath {
  final String id;
  final String userId;
  final String storageSourceId;
  final String path;
  final bool isActive;
  final int movieCount;
  final DateTime? lastScanAt;
  final DateTime createdAt;

  ScanPath({
    required this.id,
    required this.userId,
    required this.storageSourceId,
    required this.path,
    required this.isActive,
    required this.movieCount,
    this.lastScanAt,
    required this.createdAt,
  });

  factory ScanPath.fromJson(Map<String, dynamic> json) {
    return ScanPath(
      id: json['id'],
      userId: json['user_id'],
      storageSourceId: json['storage_source_id'],
      path: json['path'],
      isActive: json['is_active'] ?? true,
      movieCount: json['movie_count'] ?? 0,
      lastScanAt: json['last_scan_at'] != null 
          ? DateTime.parse(json['last_scan_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
