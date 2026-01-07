import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

/// API 客户端 Provider
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// 认证仓库 Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

/// 认证状态
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// 认证 Provider
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthNotifier(this._repository) : super(AuthState()) {
    _checkAuthStatus();
  }

  /// 检查认证状态
  Future<void> _checkAuthStatus() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    
    if (token != null) {
      try {
        final user = await _repository.getCurrentUser();
        state = state.copyWith(user: user);
      } catch (e) {
        // Token 无效，清除
        await logout();
      }
    }
  }

  /// 登录
  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final request = LoginRequest(username: username, password: password);
      final response = await _repository.login(request);

      // 保存 Token
      await _storage.write(key: AppConstants.tokenKey, value: response.token);
      await _storage.write(key: AppConstants.userIdKey, value: response.user.id);
      await _storage.write(key: AppConstants.usernameKey, value: response.user.username);

      state = state.copyWith(user: response.user, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// 注册（带验证码）
  Future<void> registerWithCode(
    String username,
    String email,
    String password,
    String code,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final request = RegisterWithCodeRequest(
        username: username,
        email: email,
        password: password,
        code: code,
      );
      final user = await _repository.register(request);

      // 注册成功后自动登录
      await login(username, password);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// 登出
  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userIdKey);
    await _storage.delete(key: AppConstants.usernameKey);
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
