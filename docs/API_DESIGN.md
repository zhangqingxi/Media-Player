# API 设计文档

## 基础信息

- **Base URL**: `http://localhost:8000/api/v1`
- **认证方式**: JWT Bearer Token
- **数据格式**: JSON
- **字符编码**: UTF-8

---

## 通用响应格式

### 成功响应
```json
{
  "code": 200,
  "message": "success",
  "data": {}
}
```

### 错误响应
```json
{
  "code": 400,
  "message": "错误描述",
  "error": "ERROR_CODE"
}
```

---

## 1. 认证模块

### 1.1 用户注册
```
POST /auth/register
```

**请求体**:
```json
{
  "username": "user123",
  "email": "user@example.com",
  "password": "password123"
}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "user_id": "uuid",
    "username": "user123",
    "email": "user@example.com"
  }
}
```

### 1.2 用户登录
```
POST /auth/login
```

**请求体**:
```json
{
  "username": "user123",
  "password": "password123"
}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "access_token": "eyJ...",
    "refresh_token": "eyJ...",
    "expires_in": 3600,
    "user": {
      "id": "uuid",
      "username": "user123",
      "avatar": "url"
    }
  }
}
```

### 1.3 刷新Token
```
POST /auth/refresh
```

### 1.4 登出
```
POST /auth/logout
```

---

## 2. 存储源模块

### 2.1 添加存储源
```
POST /storage/sources
```

**请求体 - WebDAV**:
```json
{
  "type": "webdav",
  "name": "我的WebDAV",
  "config": {
    "url": "https://dav.example.com",
    "username": "user",
    "password": "pass",
    "path": "/media"
  }
}
```

**请求体 - SMB**:
```json
{
  "type": "smb",
  "name": "我的SMB",
  "config": {
    "host": "192.168.1.100",
    "port": 445,
    "username": "user",
    "password": "pass",
    "share": "media",
    "path": "/movies"
  }
}
```

**请求体 - 阿里云盘**:
```json
{
  "type": "aliyun",
  "name": "阿里云盘",
  "config": {
    "refresh_token": "token",
    "drive_id": "drive_id"
  }
}
```

### 2.2 获取存储源列表
```
GET /storage/sources
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "id": "uuid",
        "type": "webdav",
        "name": "我的WebDAV",
        "status": "connected",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "total": 1
  }
}
```

### 2.3 测试连接
```
POST /storage/sources/{id}/test
```

### 2.4 删除存储源
```
DELETE /storage/sources/{id}
```

### 2.5 浏览文件
```
GET /storage/sources/{id}/browse?path=/movies
```

### 2.6 启动目录监听
```
POST /storage/sources/{id}/watch
```

**请求体**:
```json
{
  "paths": ["/115原盘", "/115原盘/电影"],
  "auto_scrape": true,
  "recursive": true
}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "watch_id": "uuid",
    "status": "active",
    "watching_paths": ["/115原盘"]
  }
}
```

### 2.7 停止目录监听
```
DELETE /storage/sources/{id}/watch/{watch_id}
```

### 2.8 获取监听状态
```
GET /storage/sources/{id}/watch
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "watches": [
      {
        "watch_id": "uuid",
        "paths": ["/115原盘"],
        "status": "active",
        "auto_scrape": true,
        "last_event": "2024-01-01T00:00:00Z",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ]
  }
}
```

---

## 3. 媒体库模块

### 3.1 扫描媒体库
```
POST /library/scan
```

**请求体**:
```json
{
  "source_ids": ["uuid1", "uuid2"],
  "force": false
}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "task_id": "uuid",
    "status": "running"
  }
}
```

### 3.2 获取扫描进度
```
GET /library/scan/{task_id}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "task_id": "uuid",
    "status": "running",
    "progress": 45,
    "total": 100,
    "current_file": "movie.mp4"
  }
}
```

### 3.3 获取媒体列表
```
GET /library/media?type=movie&page=1&size=20&sort=created_at&order=desc
```

**查询参数**:
- `type`: movie | tv | all
- `genre`: 类型筛选
- `year`: 年份筛选
- `rating_min`: 最低评分
- `page`: 页码
- `size`: 每页数量
- `sort`: 排序字段
- `order`: asc | desc

**响应**:
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "id": "uuid",
        "type": "movie",
        "title": "电影名称",
        "original_title": "Original Title",
        "year": 2024,
        "rating": 8.5,
        "poster": "url",
        "backdrop": "url",
        "genres": ["动作", "科幻"],
        "duration": 120,
        "added_at": "2024-01-01T00:00:00Z"
      }
    ],
    "total": 100,
    "page": 1,
    "size": 20
  }
}
```

### 3.4 获取媒体详情
```
GET /library/media/{id}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "id": "uuid",
    "type": "movie",
    "title": "电影名称",
    "original_title": "Original Title",
    "year": 2024,
    "rating": 8.5,
    "poster": "url",
    "backdrop": "url",
    "genres": ["动作", "科幻"],
    "duration": 120,
    "overview": "剧情简介",
    "director": "导演",
    "cast": [
      {
        "name": "演员名",
        "character": "角色名",
        "profile": "url"
      }
    ],
    "files": [
      {
        "id": "uuid",
        "path": "/path/to/file.mp4",
        "size": 1024000000,
        "resolution": "1080p",
        "codec": "h264"
      }
    ],
    "watch_progress": 0.5,
    "is_favorite": false
  }
}
```

### 3.5 搜索媒体
```
GET /library/search?q=关键词&type=all
```

### 3.6 手动匹配
```
POST /library/media/{id}/match
```

**请求体**:
```json
{
  "tmdb_id": 12345,
  "type": "movie"
}
```

### 3.7 生成/更新 NFO 文件
```
POST /library/media/{id}/nfo
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "nfo_path": "/path/to/movie.nfo",
    "generated_at": "2024-01-01T00:00:00Z"
  }
}
```

---

## 4. 合集模块

### 4.1 获取合集列表
```
GET /collections?page=1&size=20&sort=created_at
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "id": "uuid",
        "name": "逃学威龙系列",
        "poster": "url",
        "backdrop": "url",
        "media_count": 3,
        "description": "周星驰经典系列",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "total": 50,
    "page": 1,
    "size": 20
  }
}
```

### 4.2 获取合集详情
```
GET /collections/{id}
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "id": "uuid",
    "name": "逃学威龙系列",
    "poster": "url",
    "backdrop": "url",
    "description": "周星驰经典系列",
    "media": [
      {
        "id": "uuid",
        "title": "逃学威龙",
        "year": 1991,
        "poster": "url",
        "rating": 8.5,
        "order": 1
      },
      {
        "id": "uuid",
        "title": "逃学威龙2",
        "year": 1992,
        "poster": "url",
        "rating": 8.3,
        "order": 2
      },
      {
        "id": "uuid",
        "title": "逃学威龙3龙过鸡年",
        "year": 1993,
        "poster": "url",
        "rating": 7.8,
        "order": 3
      }
    ],
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 4.3 创建合集
```
POST /collections
```

**请求体**:
```json
{
  "name": "逃学威龙系列",
  "description": "周星驰经典系列",
  "media_ids": ["uuid1", "uuid2", "uuid3"],
  "tmdb_collection_id": 12345
}
```

### 4.4 添加影片到合集
```
POST /collections/{id}/media
```

**请求体**:
```json
{
  "media_id": "uuid",
  "order": 4
}
```

### 4.5 从合集移除影片
```
DELETE /collections/{id}/media/{media_id}
```

### 4.6 自动识别合集
```
POST /collections/auto-detect
```

根据 TMDB collection 信息自动创建合集

---

## 5. 播放模块

### 5.1 获取播放地址
```
GET /play/media/{file_id}/stream
```

**响应**:
```json
{
  "code": 200,
  "data": {
    "url": "http://localhost:8000/stream/uuid",
    "type": "direct",
    "subtitles": [
      {
        "language": "zh-CN",
        "url": "url"
      }
    ]
  }
}
```

### 5.2 视频流
```
GET /stream/{file_id}
```

支持 Range 请求

### 5.3 保存播放进度
```
POST /play/progress
```

**请求体**:
```json
{
  "media_id": "uuid",
  "file_id": "uuid",
  "progress": 120,
  "duration": 7200
}
```

### 5.4 获取播放进度
```
GET /play/progress/{media_id}
```

**注意**: 播放功能暂时预留，具体实现待定

---

## 6. 用户功能模块

### 6.1 收藏/取消收藏
```
POST /user/favorites/{media_id}
DELETE /user/favorites/{media_id}
```

### 6.2 获取收藏列表
```
GET /user/favorites?page=1&size=20
```

### 6.3 获取观看历史
```
GET /user/history?page=1&size=20
```

### 6.4 添加标签
```
POST /user/tags
```

**请求体**:
```json
{
  "media_id": "uuid",
  "tags": ["想看", "经典"]
}
```

---

## 7. WebSocket 接口

### 7.1 连接
```
WS /ws?token=jwt_token
```

### 7.2 消息格式

**扫描进度推送**:
```json
{
  "type": "scan_progress",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "uuid",
    "status": "scanning",
    "progress": 45,
    "total": 100,
    "current_file": "/115原盘/movie.mp4",
    "found_files": 45
  }
}
```

**刮削进度推送**:
```json
{
  "type": "scrape_progress",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "uuid",
    "status": "scraping",
    "progress": 30,
    "total": 100,
    "current_media": "逃学威龙",
    "success": 28,
    "failed": 2
  }
}
```

**文件监听通知**:
```json
{
  "type": "file_watch",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "event": "created",
    "source_id": "uuid",
    "source_name": "115原盘",
    "path": "/115原盘/电影/新电影.mp4",
    "size": 1024000000
  }
}
```

**新影片入库通知**:
```json
{
  "type": "media_added",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "media_id": "uuid",
    "title": "逃学威龙",
    "year": 1991,
    "poster": "url",
    "source": "115原盘"
  }
}
```

**任务完成通知**:
```json
{
  "type": "task_completed",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "uuid",
    "task_type": "scan",
    "status": "completed",
    "summary": {
      "total_files": 100,
      "new_media": 10,
      "updated_media": 5,
      "failed": 2
    }
  }
}
```

**播放进度同步**:
```json
{
  "type": "play_sync",
  "data": {
    "media_id": "uuid",
    "progress": 120,
    "device": "iPhone"
  }
}
```

---

## 错误码

| 错误码 | 说明 |
|--------|------|
| 400 | 请求参数错误 |
| 401 | 未认证 |
| 403 | 无权限 |
| 404 | 资源不存在 |
| 409 | 资源冲突 |
| 500 | 服务器错误 |
| 1001 | 用户名已存在 |
| 1002 | 密码错误 |
| 2001 | 存储源连接失败 |
| 3001 | 刮削失败 |
| 4001 | 文件不存在 |

---

## 认证说明

所有需要认证的接口，请在请求头中添加:
```
Authorization: Bearer {access_token}
```

Token 过期后使用 refresh_token 刷新。
