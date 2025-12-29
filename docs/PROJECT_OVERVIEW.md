# Media Player - 项目总览

## 项目简介

一款现代化的智能媒体库管理系统，支持多端同步、自动刮削、多种存储协议。

## 技术栈

### 客户端
- **框架**: Flutter 3.x
- **状态管理**: Riverpod
- **视频播放**: media_kit
- **网络请求**: dio
- **本地存储**: hive
- **平台支持**: Android、iOS、Windows、macOS、Linux

### 服务端
- **语言**: Rust
- **Web框架**: Axum
- **异步运行时**: Tokio
- **数据库**: PostgreSQL + SQLx
- **缓存**: Redis
- **ORM**: SeaORM

## 核心功能

### 1. 多源媒体聚合
- 阿里云盘
- 百度网盘
- 115网盘
- WebDAV
- SMB/CIFS
- 本地目录

### 2. 智能刮削
- TMDB 电影数据库
- 豆瓣电影
- 自动识别影片信息
- 海报、剧照下载
- 演员、导演信息
- 评分、简介

### 3. 媒体库管理
- 电影分类
- 电视剧季集管理
- 系列影片聚合
- **合集功能**（增强功能）
  - 自动识别系列影片（如"逃学威龙三部曲"）
  - 手动创建合集
  - 合集海报墙展示
  - 合集连续播放
- 智能搜索
- 标签管理
- 收藏夹
- **NFO 文件维护**
  - 自动生成 NFO
  - 导入已有 NFO
  - Kodi/Plex/Emby 兼容

### 4. 播放功能
- 在线流式播放
- 断点续播
- 播放记录同步
- 多端同步
- 字幕支持
- 倍速播放

### 5. 用户系统
- 多用户支持
- 权限管理
- 观看历史
- 个人收藏
- 设备管理

## 项目结构

```
Media-Player/
├── client/                 # Flutter 客户端
│   ├── lib/
│   │   ├── core/          # 核心功能
│   │   ├── features/      # 功能模块
│   │   ├── shared/        # 共享组件
│   │   └── main.dart
│   ├── android/
│   ├── ios/
│   ├── windows/
│   ├── macos/
│   ├── linux/
│   └── pubspec.yaml
│
├── service/               # Rust 服务端
│   ├── src/
│   │   ├── api/          # HTTP API
│   │   ├── service/      # 业务逻辑
│   │   ├── repository/   # 数据访问
│   │   ├── model/        # 数据模型
│   │   └── main.rs
│   ├── migrations/       # 数据库迁移
│   └── Cargo.toml
│
├── docs/                  # 文档
│   ├── PROJECT_OVERVIEW.md
│   ├── DEVELOPMENT_PLAN.md
│   ├── API_DESIGN.md
│   └── UI_DESIGN.md
│
├── service.bak/          # 旧版本备份（不提交）
├── demo/                 # 演示资源
├── .gitignore
└── README.md
```

## 开发原则

1. **性能优先**: 异步处理、并发优化
2. **用户体验**: 流畅的动画、快速响应
3. **代码质量**: 类型安全、错误处理
4. **可维护性**: 模块化设计、清晰架构
5. **安全性**: 数据加密、权限控制

## 部署方式

- **服务端**: Docker 容器化部署
- **客户端**: 
  - Android/iOS: 应用商店
  - Desktop: 安装包分发
  - Web: 静态托管

## 开发环境

- Rust 1.75+
- Flutter 3.16+
- PostgreSQL 15+
- Redis 7+
- Docker & Docker Compose
