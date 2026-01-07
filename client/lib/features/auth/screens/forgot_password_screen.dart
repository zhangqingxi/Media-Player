import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/utils/animations.dart';
import '../providers/auth_provider.dart';
import '../models/verification_code_type.dart';

/// 现代化找回密码页面（两步流程）
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _codeSent = false;
  int _countdown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  /// 发送验证码
  Future<void> _sendCode() async {
    if (_emailController.text.isEmpty) {
      _showError('请输入邮箱');
      return;
    }
    
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_emailController.text)) {
      _showError('请输入有效的邮箱地址');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.sendCode(_emailController.text, VerificationCodeType.resetPassword);
      
      setState(() {
        _codeSent = true;
        _countdown = 60;
      });
      
      _startCountdown();
      _showSuccess('验证码已发送到您的邮箱');
    } catch (e) {
      _showError('发送失败: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 倒计时
  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  /// 重置密码
  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.resetPassword(
        _emailController.text,
        _codeController.text,
        _passwordController.text,
      );

      if (mounted) {
        _showSuccess('密码重置成功！');
        await Future.delayed(const Duration(seconds: 1));
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showError('重置失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Text(
                      _codeSent ? '步骤 2/2' : '步骤 1/2',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              // 内容区域
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.radiusXLarge),
                      topRight: Radius.circular(AppTheme.radiusXLarge),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: AppAnimations.fadeIn(
                      child: _codeSent ? _buildStep2() : _buildStep1(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 第一步：输入邮箱，发送验证码
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        
        // 图标
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.warningGradient,
            shape: BoxShape.circle,
            boxShadow: AppTheme.cardShadow,
          ),
          child: const Icon(
            Icons.lock_reset,
            size: 40,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 24),
        
        // 标题
        const Text(
          '找回密码',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        
        const SizedBox(height: 8),
        
        Text(
          '输入您的邮箱地址，我们将发送验证码',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
        
        const SizedBox(height: 40),
        
        // 邮箱输入
        CustomTextField(
          controller: _emailController,
          label: '邮箱地址',
          hint: 'your@email.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          enabled: !_isLoading,
        ),
        
        const SizedBox(height: 24),
        
        // 发送验证码按钮
        GradientButton(
          text: '发送验证码',
          onPressed: _isLoading ? null : _sendCode,
          isLoading: _isLoading,
          gradient: AppColors.warningGradient,
        ),
        
        const SizedBox(height: 24),
        
        // 返回登录
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '记起密码了？',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('返回登录'),
            ),
          ],
        ),
      ],
    );
  }

  /// 第二步：输入验证码和新密码
  Widget _buildStep2() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          
          // 图标
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.successGradient,
              shape: BoxShape.circle,
              boxShadow: AppTheme.cardShadow,
            ),
            child: const Icon(
              Icons.vpn_key,
              size: 40,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // 标题
          const Text(
            '设置新密码',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            '验证码已发送到 ${_emailController.text}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // 验证码输入
          CodeTextField(
            controller: _codeController,
            countdown: _countdown,
            onResend: _countdown == 0 ? _sendCode : null,
            validator: (value) {
              if (value == null || value.isEmpty) return '请输入验证码';
              if (value.length != 6) return '验证码为6位数字';
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // 新密码输入
          CustomTextField(
            controller: _passwordController,
            label: '新密码',
            hint: '至少6个字符',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) return '请输入新密码';
              if (value.length < 6) return '密码至少6个字符';
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // 确认密码输入
          CustomTextField(
            controller: _confirmPasswordController,
            label: '确认新密码',
            hint: '再次输入新密码',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) return '请确认新密码';
              if (value != _passwordController.text) return '两次输入的密码不一致';
              return null;
            },
          ),
          
          const SizedBox(height: 32),
          
          // 重置密码按钮
          GradientButton(
            text: '重置密码',
            onPressed: _isLoading ? null : _resetPassword,
            isLoading: _isLoading,
            gradient: AppColors.successGradient,
          ),
          
          const SizedBox(height: 16),
          
          // 返回上一步
          TextButton(
            onPressed: () {
              setState(() {
                _codeSent = false;
                _codeController.clear();
              });
            },
            child: const Text('返回上一步'),
          ),
        ],
      ),
    );
  }
}
