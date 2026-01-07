import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_model.dart';
import '../models/verification_code_type.dart';

/// 认证仓库
class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  /// 登录
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/login',
        data: request.toJson(),
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 发送验证码（统一接口）
  Future<void> sendCode(String email, VerificationCodeType type) async {
    try {
      await _apiClient.dio.post(
        '/auth/send-code',
        data: {
          'email': email,
          'type': type.value,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 注册（带验证码）
  Future<UserModel> register(RegisterWithCodeRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/register',
        data: request.toJson(),
      );

      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 获取当前用户信息
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get('/auth/me');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
  
  /// 重置密码
  Future<void> resetPassword(String email, String code, String newPassword) async {
    try {
      await _apiClient.dio.post(
        '/auth/reset-password',
        data: {
          'email': email,
          'code': code,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
