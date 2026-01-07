class StorageSource {
  final String id;
  final String userId;
  final String name;
  final String storageType;
  final String config;
  final DateTime createdAt;
  final DateTime updatedAt;

  StorageSource({
    required this.id,
    required this.userId,
    required this.name,
    required this.storageType,
    required this.config,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StorageSource.fromJson(Map<String, dynamic> json) {
    return StorageSource(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      storageType: json['storage_type'],
      config: json['config'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  String get displayType {
    switch (storageType) {
      case 'local':
        return '本地存储';
      case 'webdav':
        return 'WebDAV';
      case 'smb':
        return 'SMB';
      case '115':
        return '115网盘';
      default:
        return storageType;
    }
  }
}
