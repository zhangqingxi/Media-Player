/// 验证码类型（与后端保持一致）
enum VerificationCodeType {
  /// 注册验证码
  register('register'),
  
  /// 密码重置验证码
  resetPassword('reset_password');

  const VerificationCodeType(this.value);
  
  final String value;
}
