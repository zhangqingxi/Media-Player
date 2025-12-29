# Media Player Client

Flutter 客户端应用

## 开发环境

- Flutter 3.16+
- Dart 3.2+

## 快速开始

```bash
# 安装依赖
flutter pub get

# 运行代码生成
flutter pub run build_runner build

# 运行应用
flutter run -d windows  # Windows
flutter run -d android  # Android
flutter run -d ios      # iOS
```

## 项目结构

```
lib/
├── core/              # 核心功能
│   ├── api/          # API 客户端
│   ├── config/       # 配置
│   ├── constants/    # 常量
│   └── utils/        # 工具函数
├── features/          # 功能模块
│   ├── auth/         # 认证
│   ├── library/      # 媒体库
│   ├── player/       # 播放器
│   └── settings/     # 设置
├── shared/            # 共享组件
│   ├── models/       # 数据模型
│   ├── providers/    # 状态管理
│   ├── widgets/      # 通用组件
│   └── theme/        # 主题
└── main.dart          # 入口文件
```

## 开发规范

- 使用 Riverpod 进行状态管理
- 使用 Go Router 进行路由管理
- 遵循 Flutter 官方代码规范
- 使用 flutter_lints 进行代码检查
