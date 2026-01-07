# 媒体播放器后端服务

基于 Go + Gin + PostgreSQL 的媒体播放器后端 API 服务。

## 技术栈

- Go 1.21+
- Gin Web Framework
- PostgreSQL 15+
- JWT 认证
- bcrypt 密码加密

## 项目结构

```
server/
├── cmd/
│   └── server/
│       └── main.go           # 程序入口
├── internal/
│   ├── config/              # 配置管理
│   ├── database/            # 数据库连接
│   ├── handler/             # HTTP 处理器
│   ├── middleware/          # 中间件
│   ├── model/               # 数据模型
│   ├── repository/          # 数据访问层
│   ├── router/              # 路由配置
│   └── service/             # 业务逻辑层
├── migrations/              # 数据库迁移
├── .env                     # 环境变量
├── .env.example            # 环境变量示例
└── go.mod                  # Go 依赖
```

## 快速开始

### 1. 安装依赖

```bash
cd server
go mod download
```

### 2. 配置环境变量

```bash
cp .env.example .env
# 编辑 .env 文件，配置数据库连接等
```

### 3. 初始化数据库

```bash
# 创建数据库
createdb media_player

# 运行迁移（程序启动时自动执行）
```

### 4. 启动服务

```bash
go run cmd/server/main.go
```

服务将在 `http://localhost:8000` 启动。

## API 文档

详见 [docs/API.md](../docs/API.md)

### 主要接口

- `POST /api/v1/auth/register` - 用户注册
- `POST /api/v1/auth/login` - 用户登录
- `GET /api/v1/movies` - 获取电影列表
- `GET /api/v1/movies/:id` - 获取电影详情
- `GET /api/v1/watch-history` - 获取观看历史
- `POST /api/v1/watch-history` - 更新观看进度

## 开发

### 运行测试

```bash
go test ./...
```

### 代码格式化

```bash
go fmt ./...
```

### 构建

```bash
go build -o bin/server cmd/server/main.go
```

## 部署

### Docker

```bash
docker build -t media-player-server .
docker run -p 8000:8000 --env-file .env media-player-server
```

### 二进制部署

```bash
# 构建
go build -o media-player-server cmd/server/main.go

# 运行
./media-player-server
```

## 环境变量

| 变量名 | 说明 | 默认值 |
|--------|------|--------|
| APP_PORT | 服务端口 | 8000 |
| DATABASE_URL | 数据库连接 | - |
| JWT_SECRET | JWT 密钥 | - |
| JWT_EXPIRES_IN | Token 有效期（秒） | 86400 |

## 数据库架构

采用**共享元数据 + 用户私有文件**架构：

- `movies_metadata` - 电影元数据（全局共享，通过 tmdb_id 去重）
- `user_movie_files` - 用户电影文件（用户私有，关联元数据）
- `tv_shows_metadata` - 电视剧元数据（全局共享）
- `user_tv_show_files` - 用户电视剧文件（用户私有）

详见 [migrations/20250105000001_init_schema.up.sql](migrations/20250105000001_init_schema.up.sql)
