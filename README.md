# Media Player

一款现代化的智能媒体库管理系统，支持多端同步、自动刮削、多种存储协议。

## ✨ 特性

- 🎬 **智能刮削** - 自动识别影片信息，生成精美海报墙
- 📁 **多源聚合** - 支持阿里云盘、百度网盘、WebDAV、SMB、本地文件
- 🎥 **流畅播放** - 在线流式播放，断点续播，多端同步
- 📱 **跨平台** - Android、iOS、Windows、macOS、Linux 全平台支持
- 🚀 **高性能** - Rust 服务端，异步处理，极致性能
- 🎨 **现代化 UI** - Flutter 打造，流畅动画，精美界面

## 🛠️ 技术栈

### 客户端
- Flutter 3.x
- Riverpod (状态管理)
- media_kit (视频播放)
- Go Router (路由)

### 服务端
- Rust
- Axum (Web 框架)
- PostgreSQL (数据库)
- Redis (缓存)
- Tokio (异步运行时)

## 📦 快速开始

### 环境要求

- Rust 1.75+
- Flutter 3.16+
- PostgreSQL 15+
- Redis 7+
- Docker (可选)

### 服务端启动

```bash
cd service

# 配置环境变量
cp .env.example .env

# 编辑 .env 文件，配置以下重要信息：
# - DATABASE_URL: PostgreSQL 连接地址
# - JWT_SECRET: JWT 密钥（生产环境必须修改）
# - TMDB_API_KEY: TMDB API 密钥（用于刮削）
# - 115网盘配置（可选）:
#   - DRIVE_115_APP_ID
#   - DRIVE_115_APP_KEY

# 运行数据库迁移
cargo install sqlx-cli
sqlx migrate run

# 启动服务
cargo run --release
```

### 获取 API 密钥

#### TMDB API Key
1. 访问 [TMDB](https://www.themoviedb.org/)
2. 注册账号并登录
3. 进入 Settings -> API
4. 申请 API Key（选择 Developer）
5. 复制 API Read Access Token 到 `.env` 的 `TMDB_API_KEY`

#### 115网盘（可选）
如需支持115网盘，请联系115官方获取 AppID 和 AppKey

### 客户端启动

```bash
cd client

# 安装依赖
flutter pub get

# 运行（选择平台）
flutter run -d windows
flutter run -d android
flutter run -d ios
```

### Docker 部署

```bash
docker-compose up -d
```

## 📖 文档

- [项目总览](docs/PROJECT_OVERVIEW.md)
- [开发计划](docs/DEVELOPMENT_PLAN.md)
- [API 设计](docs/API_DESIGN.md)
- [技术栈详解](docs/TECH_STACK.md)
- [代码规范](docs/CODE_STANDARDS.md) ⭐
- [实时通信架构](docs/REALTIME_ARCHITECTURE.md)
- [NFO 格式说明](docs/NFO_FORMAT.md)
- [合集功能设计](docs/COLLECTION_DESIGN.md)
- [快速参考](docs/QUICK_REFERENCE.md)

## 🗺️ 开发路线图

- [x] 项目初始化
- [ ] 用户认证系统
- [ ] 存储源管理
- [ ] 媒体扫描与刮削
- [ ] 媒体库展示
- [ ] 视频播放
- [ ] 高级功能
- [ ] 性能优化
- [ ] 测试与部署

详细进度查看 [开发计划](docs/DEVELOPMENT_PLAN.md)

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

## 🙏 致谢

- [TMDB](https://www.themoviedb.org/) - 影片数据
- [网易爆米花](https://bmh.163.com/) - 功能参考

---

**注意**: 本项目仅供学习交流使用，请勿用于商业用途。
