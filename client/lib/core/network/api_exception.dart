import 'package:dio/dio.dart';

/// API 异常类
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  /// 从 DioException 创建 ApiException
  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('连接超时，请检查网络', null);
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        String message = '请求失败';
        if (data is Map && data.containsKey('message')) {
          message = data['message'];
        } else if (data is Map && data.containsKey('error')) {
          message = data['error'];
        }
        
        return ApiException(message, statusCode);
      
      case DioExceptionType.cancel:
        return ApiException('请求已取消', null);
      
      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          return ApiException('网络连接失败，请检查网络', null);
        }
        return ApiException('未知错误: ${error.message}', null);
      
      default:
        return ApiException('请求失败', null);
    }
  }

  @override
  String toString() => message;
}
