import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// 用户模型
@JsonSerializable()
class UserModel {
  final String id;
  final String username;
  final String email;
  final String? avatar;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.avatar,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}

/// 登录请求
@JsonSerializable()
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({
    required this.username,
    required this.password,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

/// 登录响应
@JsonSerializable()
class AuthResponse {
  @JsonKey(name: 'access_token')
  final String token;
  
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  
  @JsonKey(name: 'expires_in')
  final int expiresIn;
  
  final UserModel user;

  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}

/// 注册请求（带验证码）
@JsonSerializable()
class RegisterWithCodeRequest {
  final String username;
  final String email;
  final String password;
  final String code;

  RegisterWithCodeRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.code,
  });

  factory RegisterWithCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterWithCodeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterWithCodeRequestToJson(this);
}

/// 注册请求（不带验证码，用于兼容）
@JsonSerializable()
class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String code;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.code,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}
