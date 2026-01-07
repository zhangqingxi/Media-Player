import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';

/// API 客户端 Provider
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
