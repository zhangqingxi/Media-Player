# 技术栈详细说明

## 服务端 - Rust

### 核心框架
```toml
[dependencies]
# Web 框架
axum = "0.7"
tokio = { version = "1", features = ["full"] }
tower = "0.4"
tower-http = { version = "0.5", features = ["cors", "trace"] }

# 序列化
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"

# 数据库
sqlx = { version = "0.7", features = ["runtime-tokio-rustls", "postgres", "uuid", "chrono"] }
sea-orm = { version = "0.12", features = ["sqlx-postgres", "runtime-tokio-rustls"] }

# Redis
redis = { version = "0.24", features = ["tokio-comp", "connection-manager"] }

# 认证
jsonwebtoken = "9.2"
argon2 = "0.5"

# 配置
config = "0.14"
dotenvy = "0.15"

# 日志
tracing = "0.1"
tracing-subscriber = { version = "0.3", features = ["env-filter"] }

# 错误处理
anyhow = "1.0"
thiserror = "1.0"

# HTTP 客户端
reqwest = { version = "0.11", features = ["json", "stream"] }

# 异步
futures = "0.3"
async-trait = "0.1"

# 文件监听
notify = "6.1"

# WebSocket
tokio-tungstenite = "0.21"

# 工具
uuid = { version = "1.6", features = ["v4", "serde"] }
chrono = { version = "0.4", features = ["serde"] }
```

### 存储协议
```toml
# WebDAV
reqwest-dav = "0.2"

# SMB (需要自己封装或使用 FFI)
# 可能需要调用 libsmbclient

# 云盘 SDK (需要自己实现)
# 阿里云盘、百度网盘的 Rust SDK
```

### 媒体处理
```toml
# 视频元数据
ffmpeg-next = "6.0"

# 图片处理
image = "0.24"
```

---

## 客户端 - Flutter

### 核心依赖
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # 状态管理
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  
  # 路由
  go_router: ^13.0.0
  
  # 网络请求
  dio: ^5.4.0
  retrofit: ^4.0.3
  
  # WebSocket
  web_socket_channel: ^2.4.0
  
  # 本地存储
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.2
  
  # 安全存储
  flutter_secure_storage: ^9.0.0
  
  # 视频播放
  media_kit: ^1.1.10
  media_kit_video: ^1.2.4
  media_kit_libs_video: ^1.0.4
  
  # 图片
  cached_network_image: ^3.3.1
  flutter_cache_manager: ^3.3.1
  
  # UI 组件
  flutter_screenutil: ^5.9.0
  shimmer: ^3.0.0
  pull_to_refresh: ^2.0.0
  
  # 工具
  intl: ^0.19.0
  path_provider: ^2.1.2
  url_launcher: ^6.2.4
  
  # 日志
  logger: ^2.0.2

dev_dependencies:
  # 代码生成
  build_runner: ^2.4.8
  riverpod_generator: ^2.3.9
  retrofit_generator: ^8.0.6
  hive_generator: ^2.0.1
  json_serializable: ^6.7.1
  
  # 图标
  flutter_launcher_icons: ^0.13.1
  
  # 测试
  flutter_test:
    sdk: flutter
  mockito: ^5.4.4
```

### 平台特定
```yaml
# Android
dependencies:
  android_intent_plus: ^4.0.3

# iOS
# 需要配置 Info.plist 权限

# Desktop
dependencies:
  window_manager: ^0.3.8
  tray_manager: ^0.2.1
```

---

## 数据库设计

### PostgreSQL 表结构

#### users 表
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar VARCHAR(255),
    role VARCHAR(20) DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### storage_sources 表
```sql
CREATE TABLE storage_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL, -- webdav, smb, aliyun, baidu, local
    name VARCHAR(100) NOT NULL,
    config JSONB NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### file_watches 表（目录监听）
```sql
CREATE TABLE file_watches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id UUID REFERENCES storage_sources(id) ON DELETE CASCADE,
    paths TEXT[] NOT NULL,                 -- 监听的路径列表
    auto_scrape BOOLEAN DEFAULT true,      -- 是否自动刮削
    recursive BOOLEAN DEFAULT true,        -- 是否递归监听
    status VARCHAR(20) DEFAULT 'active',   -- active, paused, stopped
    last_event_at TIMESTAMP,               -- 最后一次事件时间
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_file_watches_source ON file_watches(source_id);
CREATE INDEX idx_file_watches_status ON file_watches(status);
```

#### scan_tasks 表（扫描任务）
```sql
CREATE TABLE scan_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    source_ids UUID[] NOT NULL,
    paths TEXT[],
    status VARCHAR(20) DEFAULT 'pending',  -- pending, running, completed, failed
    progress INTEGER DEFAULT 0,
    total INTEGER DEFAULT 0,
    current_file TEXT,
    summary JSONB,                         -- 完成后的统计信息
    error TEXT,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_scan_tasks_user ON scan_tasks(user_id);
CREATE INDEX idx_scan_tasks_status ON scan_tasks(status);
```

#### media 表
```sql
CREATE TABLE media (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type VARCHAR(10) NOT NULL, -- movie, tv
    title VARCHAR(255) NOT NULL,
    original_title VARCHAR(255),
    year INTEGER,
    rating DECIMAL(3,1),
    poster VARCHAR(255),
    backdrop VARCHAR(255),
    overview TEXT,
    genres JSONB,
    director VARCHAR(100),
    cast JSONB,
    duration INTEGER,
    tmdb_id INTEGER,
    imdb_id VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_media_type ON media(type);
CREATE INDEX idx_media_title ON media(title);
CREATE INDEX idx_media_year ON media(year);
```

#### media_files 表
```sql
CREATE TABLE media_files (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    media_id UUID REFERENCES media(id) ON DELETE CASCADE,
    source_id UUID REFERENCES storage_sources(id) ON DELETE CASCADE,
    path TEXT NOT NULL,
    size BIGINT,
    resolution VARCHAR(20),
    codec VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### watch_progress 表
```sql
CREATE TABLE watch_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    media_id UUID REFERENCES media(id) ON DELETE CASCADE,
    file_id UUID REFERENCES media_files(id) ON DELETE CASCADE,
    progress INTEGER NOT NULL, -- 秒
    duration INTEGER NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, media_id)
);
```

#### favorites 表
```sql
CREATE TABLE favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    media_id UUID REFERENCES media(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, media_id)
);
```

#### collections 表（合集）
```sql
CREATE TABLE collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    poster VARCHAR(255),
    backdrop VARCHAR(255),
    tmdb_collection_id INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_collections_name ON collections(name);
```

#### collection_media 表（合集-影片关联）
```sql
CREATE TABLE collection_media (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    collection_id UUID REFERENCES collections(id) ON DELETE CASCADE,
    media_id UUID REFERENCES media(id) ON DELETE CASCADE,
    order_num INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(collection_id, media_id)
);

CREATE INDEX idx_collection_media_collection ON collection_media(collection_id);
CREATE INDEX idx_collection_media_media ON collection_media(media_id);
```

#### nfo_files 表（NFO 文件记录）
```sql
CREATE TABLE nfo_files (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    media_id UUID REFERENCES media(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    content TEXT,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_nfo_files_media ON nfo_files(media_id);
```

---

## Redis 缓存策略

### 缓存键设计
```
# 用户信息
user:{user_id}

# 媒体列表
media:list:{type}:{page}:{size}

# 媒体详情
media:detail:{media_id}

# 搜索结果
search:{query}:{page}

# 播放进度
progress:{user_id}:{media_id}

# Token 黑名单
token:blacklist:{token}
```

### 过期时间
- 用户信息: 1小时
- 媒体列表: 5分钟
- 媒体详情: 30分钟
- 搜索结果: 10分钟
- 播放进度: 实时更新，不过期

---

## 开发工具

### 服务端
- **IDE**: VSCode + rust-analyzer
- **调试**: LLDB
- **测试**: cargo test
- **格式化**: rustfmt
- **Lint**: clippy

### 客户端
- **IDE**: VSCode / Android Studio
- **调试**: Flutter DevTools
- **测试**: flutter test
- **格式化**: dart format
- **分析**: flutter analyze

### 通用
- **版本控制**: Git
- **API 测试**: Postman / Insomnia
- **数据库管理**: DBeaver
- **容器**: Docker Desktop

---

## 部署架构

```
┌─────────────┐
│   Nginx     │ (反向代理 + 静态文件)
└──────┬──────┘
       │
┌──────▼──────┐
│  Rust API   │ (多实例 + 负载均衡)
└──────┬──────┘
       │
   ┌───┴───┐
   │       │
┌──▼──┐ ┌─▼────┐
│ PG  │ │Redis │
└─────┘ └──────┘
```

### Docker Compose
```yaml
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: media_player
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  api:
    build: ./service
    environment:
      DATABASE_URL: postgres://admin:password@postgres/media_player
      REDIS_URL: redis://redis:6379
    ports:
      - "8000:8000"
    depends_on:
      - postgres
      - redis

volumes:
  postgres_data:
```
