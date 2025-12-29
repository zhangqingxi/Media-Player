# 快速开始指南

## 前置要求

### 服务端开发
- Rust 1.75+ ([安装指南](https://www.rust-lang.org/tools/install))
- PostgreSQL 15+ ([下载](https://www.postgresql.org/download/))
- Redis 7+ ([下载](https://redis.io/download))
- Docker (可选，用于容器化部署)

### 客户端开发
- Flutter 3.16+ ([安装指南](https://docs.flutter.dev/get-started/install))
- Android Studio / Xcode (移动端开发)
- Visual Studio (Windows 桌面开发)

## 项目初始化

### 1. 克隆仓库

```bash
git clone https://github.com/zhangqingxi/Media-Player.git
cd Media-Player
```

### 2. 服务端设置

```bash
cd service

# 复制环境变量文件
copy .env.example .env

# 编辑 .env 文件，配置数据库等信息
# 特别注意修改：
# - DATABASE_URL
# - JWT_SECRET
# - TMDB_API_KEY

# 安装 SQLx CLI（用于数据库迁移）
cargo install sqlx-cli --no-default-features --features postgres

# 创建数据库
sqlx database create

# 运行迁移（TODO: 后续添加迁移文件）
# sqlx migrate run

# 运行服务
cargo run
```

服务将在 `http://localhost:8000` 启动

### 3. 客户端设置

```bash
cd client

# 安装依赖
flutter pub get

# 运行代码生成
flutter pub run build_runner build --delete-conflicting-outputs

# 运行应用（选择目标平台）
flutter run -d windows    # Windows
flutter run -d android    # Android
flutter run -d ios        # iOS
flutter run -d macos      # macOS
flutter run -d linux      # Linux
```

## 使用 Docker 快速启动

```bash
# 启动所有服务
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

服务地址：
- API: http://localhost:8000
- PostgreSQL: localhost:5432
- Redis: localhost:6379

## 开发工具推荐

### IDE
- **Rust**: VSCode + rust-analyzer
- **Flutter**: VSCode / Android Studio

### VSCode 扩展
- rust-analyzer
- Flutter
- Dart
- Better TOML
- Docker

### 其他工具
- **API 测试**: Postman / Insomnia
- **数据库管理**: DBeaver / pgAdmin
- **Redis 管理**: RedisInsight

## 项目结构

```
Media-Player/
├── service/           # Rust 服务端
│   ├── src/          # 源代码
│   ├── Cargo.toml    # 依赖配置
│   └── .env          # 环境变量
│
├── client/           # Flutter 客户端
│   ├── lib/          # 源代码
│   └── pubspec.yaml  # 依赖配置
│
├── docs/             # 文档
├── docker-compose.yml
└── README.md
```

## 常见问题

### 1. Rust 编译错误

```bash
# 更新 Rust
rustup update

# 清理缓存
cargo clean
```

### 2. Flutter 依赖问题

```bash
# 清理缓存
flutter clean
flutter pub get
```

### 3. 数据库连接失败

检查 `.env` 文件中的 `DATABASE_URL` 是否正确，确保 PostgreSQL 服务已启动。

### 4. 端口被占用

修改 `.env` 文件中的 `PORT` 配置。

## 下一步

1. 阅读 [开发计划](docs/DEVELOPMENT_PLAN.md) 了解项目进度
2. 查看 [API 设计](docs/API_DESIGN.md) 了解接口规范
3. 参考 [技术栈详解](docs/TECH_STACK.md) 深入了解技术选型

## 获取帮助

- 提交 Issue: https://github.com/zhangqingxi/Media-Player/issues
- 查看文档: [docs/](docs/)

---

Happy Coding! 🚀
