# Media Player Service

Rust 服务端

## 快速开始

### 1. 安装依赖

确保已安装：
- Rust 1.75+
- PostgreSQL 15+
- Redis 7+

### 2. 配置环境变量

```bash
cp .env.example .env
```

编辑 `.env` 文件，配置数据库连接和 JWT 密钥。

### 3. 创建数据库

```bash
# 创建数据库
createdb media_player

# 或使用 psql
psql -U postgres -c "CREATE DATABASE media_player;"
```

### 4. 运行数据库迁移

```bash
# 安装 sqlx-cli
cargo install sqlx-cli --no-default-features --features postgres

# 运行迁移
sqlx migrate run
```

### 5. 运行服务

```bash
# 开发模式
cargo run

# 生产模式
cargo run --release
```

服务将在 `http://localhost:8000` 启动。

## API 测试

### 注册用户

```bash
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'
```

### 登录

```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

### 健康检查

```bash
curl http://localhost:8000/api/v1/health
```

## 开发

### 代码检查

```bash
cargo clippy
```

### 格式化

```bash
cargo fmt
```

### 测试

```bash
cargo test
```

## 项目结构

```
src/
├── main.rs              # 程序入口
├── config.rs            # 配置管理
├── error.rs             # 错误处理
├── api/                 # HTTP API 层
│   ├── auth.rs         # 认证接口
│   └── health.rs       # 健康检查
├── service/             # 业务逻辑层
│   └── auth_service.rs # 认证服务
├── repository/          # 数据访问层
│   └── user_repository.rs
├── model/               # 数据模型
│   └── user.rs
├── middleware/          # 中间件
│   └── auth.rs         # 认证中间件
└── utils/               # 工具函数
    └── jwt.rs          # JWT 工具
```

## 已完成功能

- [x] 用户注册
- [x] 用户登录
- [x] JWT 认证
- [x] 密码加密（Argon2）
- [x] 错误处理
- [x] 数据库连接池

## 下一步

- [ ] 刷新 Token
- [ ] 用户信息更新
- [ ] 存储源管理
- [ ] 媒体扫描
