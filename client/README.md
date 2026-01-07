# Flutter 客户端开发指南

## 🚀 快速开始

### 1. 安装依赖
```bash
flutter pub get
```

### 2. 启动开发模式

#### Windows 桌面应用
```bash
# 方式1：使用脚本（推荐）
run_dev.bat

# 方式2：命令行
flutter run -d windows
```

#### Web 应用
```bash
# 方式1：使用脚本（推荐）
run_web.bat

# 方式2：命令行
flutter run -d chrome --web-port 8080
```

#### Android 应用
```bash
flutter run -d android
```

### 3. 热重载使用

启动后，在终端中：
- **按 `r`** - 热重载（保持状态，快速刷新 UI）
- **按 `R`** - 热重启（重置状态，完全重启）
- **按 `q`** - 退出应用

**热重载特点：**
- ⚡ 速度快（通常 < 1 秒）
- 💾 保持应用状态
- 🎨 立即看到 UI 变化
- 🔄 自动刷新

**何时需要热重启：**
- 修改了 `main()` 函数
- 修改了全局变量
- 修改了枚举类型
- 添加了新的依赖

---

## 📁 项目结构

```
lib/
├── core/              # 核心功能
│   ├── api/          # API 客户端
│   ├── models/       # 数据模型
│   ├── utils/        # 工具类
│   └── constants/    # 常量
├── features/         # 功能模块
│   ├── auth/         # 认证（登录/注册）
│   ├── home/         # 首页
│   ├── library/      # 媒体库
│   ├── storage/      # 存储管理
│   └── profile/      # 个人中心
└── main.dart         # 入口文件
```

---

## 🎨 新首页使用

### 启用新首页

在 `lib/features/main/screens/main_screen.dart` 中：

```dart
import 'package:media_player/features/home/screens/new_home_screen.dart';

// 替换 body
body: _selectedIndex == 0
    ? const NewHomeScreen()  // 新首页
    : _pages[_selectedIndex],
```

### 新首页功能

1. **最近观看** - 显示最近观看的媒体，带播放进度
2. **电影** - 显示电影列表，带评分
3. **电视剧** - 显示电视剧列表，带评分
4. **电影合集** - 显示电影合集
5. **电视剧合集** - 显示电视剧合集
6. **未匹配** - 显示未匹配的文件

### 响应式设计

- **PC 端**（宽度 > 600px）：最大宽度 1200px，5-6 列
- **移动端**（宽度 ≤ 600px）：全屏，3 列

---

## 🔧 开发技巧

### 1. 使用 VS Code

安装插件：
- Flutter
- Dart

快捷键：
- `Ctrl+S` - 保存并自动热重载
- `F5` - 启动调试
- `Shift+F5` - 停止调试

### 2. 查看日志

```bash
# 查看所有日志
flutter logs

# 过滤日志
flutter logs | grep "ERROR"
```

### 3. 清理缓存

```bash
# 清理构建缓存
flutter clean

# 重新获取依赖
flutter pub get
```

### 4. 性能分析

```bash
# 启动性能分析
flutter run --profile

# 查看性能
flutter run --trace-startup
```

---

## 📦 常用命令

```bash
# 检查环境
flutter doctor

# 列出设备
flutter devices

# 构建 APK
flutter build apk

# 构建 Windows 应用
flutter build windows

# 构建 Web 应用
flutter build web

# 运行测试
flutter test

# 代码格式化
flutter format .

# 代码分析
flutter analyze
```

---

## 🐛 常见问题

### Q1: 热重载不生效？
**解决：** 按 `R` 进行热重启，或重新运行 `flutter run`

### Q2: 依赖安装失败？
**解决：**
```bash
flutter clean
flutter pub get
```

### Q3: 找不到设备？
**解决：**
```bash
flutter devices
# 确保设备已连接或模拟器已启动
```

### Q4: Web 应用跨域问题？
**解决：** 在 `web/index.html` 中配置 CORS，或使用代理

---

## 📚 参考资料

- [Flutter 官方文档](https://flutter.dev/docs)
- [Dart 语言指南](https://dart.dev/guides)
- [Flutter 热重载](https://flutter.dev/docs/development/tools/hot-reload)
- [Flutter 性能优化](https://flutter.dev/docs/perf)

---

## 🎯 下一步

1. ✅ 启动开发模式
2. ✅ 启用新首页
3. ⏳ 集成真实数据
4. ⏳ 添加路由配置
5. ⏳ 优化性能

---

**提示：** 修改代码后，只需按 `r` 即可立即看到效果，无需重启！
