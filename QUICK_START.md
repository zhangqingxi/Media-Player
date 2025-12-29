# 快速启动指南

## 🎉 阶段 1 已完成！

用户认证系统已经实现，现在可以运行和测试了。

## 📋 前置要求

### 必需
- ✅ Rust 1.75+ ([安装](https://www.rust-lang.org/tools/install))
- ✅ PostgreSQL 15+ ([下载](https://www.postgresql.org/download/))

### 可选
- Redis 7+ (后续功能需要)
- Flutter 3.16+ (客户端开发)

## 🚀 快速启动（5分钟）

### 1. 创建数据库

```bash
# Windows (PowerShell)
psql -U postgres -c "CREATE DATABASE media_player;"

# 或使用 pgAdmin 图形界面创建
```

### 2. 配置环境变量

```bash
cd service
copy .env.example .env
```

编辑 `.env` 文件，修改以下配置：

```env
# 数据库连接（根据你的配置修改）
DATABASE_URL=postgres://postgres:你的密码@localhost:5432/media_player

# JWT 密钥（生产环境必须修改）
JWT_SECRET=your-super-secret-key-change-this-in-production
```

### 3. 运行数据库迁移

```bash
# 安装 sqlx-cli（只需一次）
cargo install sqlx-cli --no-default-features --features postgres

# 运行迁移
sqlx migrate run
```

### 4. 启动服务

```bash
# 开发模式（带热重载）
cargo watch -x run

# 或普通模式
cargo run
```

看到以下输出表示成功：

```
🚀 Starting Media Player Service
📝 Version: 0.1.0
🌍 Environment: development
🔗 Address: http://127.0.0.1:8000
✅ Database connected
✅ Server started successfully
```

## 🧪 测试 API

### 方式 1: 使用测试脚本（推荐）

```powershell
# Windows
cd service
.\test_api.ps1
```

```bash
# Linux/Mac
cd service
chmod +x test_api.sh
./test_api.sh
```

### 方式 2: 手动测试

#### 1. 注册用户

```powershell
Invoke-RestMethod -Uri "http://localhost:8000/api/v1/auth/register" `
  -Method Post `
  -ContentType "application/json" `
  -Body '{"username":"testuser","email":"test@example.com","password":"password123"}'
```

#### 2. 登录

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8000/api/v1/auth/login" `
  -Method Post `
  -ContentType "application/json" `
  -Body '{"username":"testuser","password":"password123"}'

$response | ConvertTo-Json
```

#### 3. 健康检查

```powershell
Invoke-RestMethod -Uri "http://localhost:8000/api/v1/health"
```

## 📊 已实现功能

### ✅ 用户认证系统
- [x] 用户注册
- [x] 用户登录
- [x] JWT Token 认证
- [x] 密码加密（Argon2）
- [x] 认证中间件
- [x] 错误处理

### 🔧 技术实现
- [x] 三层架构（API → Service → Repository）
- [x] 依赖注入
- [x] 数据库连接池
- [x] 统一错误处理
- [x] 日志系统

## 📁 项目结构

```
service/
├── src/
│   ├── main.rs              # 程序入口
│   ├── config.rs            # 配置管理
│   ├── error.rs             # 错误处理
│   ├── api/                 # API 层
│   │   ├── auth.rs         # 认证接口
│   │   └── health.rs       # 健康检查
│   ├── service/             # 业务逻辑层
│   │   └── auth_service.rs # 认证服务
│   ├── repository/          # 数据访问层
│   │   └── user_repository.rs
│   ├── model/               # 数据模型
│   │   └── user.rs
│   ├── middleware/          # 中间件
│   │   └── auth.rs
│   └── utils/               # 工具函数
│       └── jwt.rs
├── migrations/              # 数据库迁移
│   └── 20241225000001_create_users_table.sql
├── Cargo.toml
├── .env.example
└── README.md
```

## 🐛 常见问题

### 1. 数据库连接失败

**错误**: `error connecting to database`

**解决**:
- 检查 PostgreSQL 是否运行
- 检查 `.env` 中的 `DATABASE_URL` 是否正确
- 确认数据库 `media_player` 已创建

### 2. 编译错误

**错误**: `failed to compile`

**解决**:
```bash
# 清理缓存
cargo clean

# 更新依赖
cargo update

# 重新编译
cargo build
```

### 3. 迁移失败

**错误**: `migration failed`

**解决**:
```bash
# 回滚迁移
sqlx migrate revert

# 重新运行
sqlx migrate run
```

## 📚 下一步

### 立即可做
1. ✅ 测试注册和登录功能
2. ✅ 查看数据库中的用户数据
3. ✅ 尝试修改代码并热重载

### 接下来开发（阶段 2）
1. 存储源管理
   - WebDAV 客户端
   - SMB 客户端
   - 云盘集成
2. 文件浏览
3. 目录监听

## 🔗 相关文档

- [完整开发计划](docs/DEVELOPMENT_PLAN.md)
- [API 设计文档](docs/API_DESIGN.md)
- [代码规范](docs/CODE_STANDARDS.md)
- [服务端 README](service/README.md)

## 💡 提示

### 开发技巧
- 使用 `cargo watch -x run` 实现热重载
- 使用 `RUST_LOG=debug cargo run` 查看详细日志
- 使用 Postman 或 Insomnia 测试 API

### 推荐工具
- **数据库管理**: DBeaver, pgAdmin
- **API 测试**: Postman, Insomnia, HTTPie
- **代码编辑**: VSCode + rust-analyzer

---

**恭喜！** 🎉 你已经成功运行了 Media Player 服务端！

现在可以：
1. 推送代码到 GitHub: `git push -u origin main`
2. 继续开发阶段 2 功能
3. 或者开始开发 Flutter 客户端
