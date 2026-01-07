/// 应用常量
class AppConstants {
  // API 配置
  static const String apiBaseUrl = 'http://localhost:8000/api/v1';
  static const int apiTimeout = 30000; // 30秒
  
  // 存储 Key
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String usernameKey = 'username';
  
  // 分页
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // 图片
  static const String placeholderImage = 'assets/images/placeholder.png';
  static const int imageCacheMaxAge = 7; // 天
  
  // 视频
  static const List<String> supportedVideoFormats = [
    'mp4', 'mkv', 'avi', 'mov', 'wmv', 'flv', 'webm',
    'm4v', 'mpg', 'mpeg', '3gp', 'ts', 'm2ts', 'rmvb',
  ];
  
  // 主题
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
}
