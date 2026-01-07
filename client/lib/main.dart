import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/main/screens/main_screen.dart';
import 'features/storage/screens/add_storage_source_screen.dart';
import 'features/storage/screens/local_storage_config_screen.dart';
import 'features/storage/screens/webdav_config_screen.dart';
import 'features/storage/screens/smb_config_screen.dart';
import 'features/storage/screens/cloud115_auth_screen.dart';

void main() {
  // Web 平台字体渲染优化
  if (kIsWeb) {
    // 强制使用 HTML 渲染器以获得更好的字体渲染
    // 在 index.html 中设置或通过命令行参数
  }
  
  runApp(
    const ProviderScope(
      child: MediaPlayerApp(),
    ),
  );
}

class MediaPlayerApp extends StatelessWidget {
  const MediaPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Media Player',
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: ThemeMode.system,
          debugShowCheckedModeBanner: false,
          home: const LoginScreen(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),
            '/home': (context) => const MainScreen(),
            '/storage/add': (context) => const AddStorageSourceScreen(),
            '/storage/local': (context) => const LocalStorageConfigScreen(),
            '/storage/webdav': (context) => const WebDAVConfigScreen(),
            '/storage/smb': (context) => const SMBConfigScreen(),
            '/storage/cloud115': (context) => const Cloud115AuthScreen(),
          },
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final baseTheme = brightness == Brightness.light 
        ? AppTheme.lightTheme 
        : AppTheme.darkTheme;
    
    // Web 平台字体优化
    if (kIsWeb) {
      return baseTheme.copyWith(
        textTheme: baseTheme.textTheme.apply(
          fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Noto Sans", sans-serif, "Apple Color Emoji", "Segoe UI Emoji", "Segoe UI Symbol", "Noto Color Emoji"',
          fontSizeFactor: 1.0,
        ),
      );
    }
    
    return baseTheme;
  }
}
