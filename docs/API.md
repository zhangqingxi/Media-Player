# API 文档

## 基础信息

**Base URL**: `http://localhost:8000/api/v1`  
**认证方式**: JWT Bearer Token  
**Content-Type**: `application/json`

---

## 认证 API

### 1. 用户注册

**POST** `/auth/register`

**请求体**:
```json
{
  "username": "testuser",
  "email": "test@example.com",
  "password": "password123"
}
```

**响应** (201):
```json
{
  "id": "uuid",
  "username": "testuser",
  "email": "test@example.com",
  "created_at": "2025-01-05T10:00:00Z"
}
```

**错误响应** (400):
```json
{
  "error": "用户名已存在"
}
```

---

### 2. 用户登录

**POST** `/auth/login`

**请求体**:
```json
{
  "username": "testuser",
  "password": "password123"
}
```

**响应** (200):
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "Bearer",
  "expires_in": 86400,
  "user": {
    "id": "uuid",
    "username": "testuser",
    "email": "test@example.com"
  }
}
```

---

### 3. 找回密码

**POST** `/auth/forgot-password`

**请求体**:
```json
{
  "email": "test@example.com"
}
```

**响应** (200):
```json
{
  "message": "重置密码邮件已发送"
}
```

---

### 4. 重置密码

**POST** `/auth/reset-password`

**请求体**:
```json
{
  "token": "reset_token",
  "password": "newpassword123"
}
```

**响应** (200):
```json
{
  "message": "密码重置成功"
}
```

---

### 5. 发送验证邮件

**POST** `/auth/send-verification`

**Headers**:
```
Authorization: Bearer {token}
```

**响应** (200):
```json
{
  "message": "验证邮件已发送"
}
```

---

## 存储源 API

### 1. 获取存储源列表

**GET** `/storage-sources`

**Headers**:
```
Authorization: Bearer {token}
```

**响应** (200):
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "本地存储",
      "type": "local",
      "config": {},
      "enabled": true
    }
  ],
  "total": 1
}
```

---

### 2. 添加存储源

**POST** `/storage-sources`

**请求体**:
```json
{
  "name": "我的115网盘",
  "type": "cloud115",
  "config": {
    "app_id": "xxx",
    "app_key": "xxx"
  }
}
```

---

## 电影 API

### 1. 获取电影列表

**GET** `/movies?page=1&limit=20`

**响应** (200):
```json
{
  "data": [
    {
      "id": "uuid",
      "title": "电影名称",
      "year": 2024,
      "rating": 8.5,
      "poster_url": "https://..."
    }
  ],
  "total": 100,
  "page": 1,
  "limit": 20
}
```

---

### 2. 获取电影详情

**GET** `/movies/{id}`

**响应** (200):
```json
{
  "id": "uuid",
  "title": "电影名称",
  "original_title": "Original Title",
  "year": 2024,
  "rating": 8.5,
  "overview": "简介...",
  "poster_url": "https://...",
  "backdrop_url": "https://...",
  "genres": ["动作", "科幻"],
  "directors": ["导演名"],
  "actors": ["演员1", "演员2"]
}
```

---

## 观看历史 API

### 1. 获取观看历史

**GET** `/watch-history?page=1&limit=20`

**响应** (200):
```json
{
  "data": [
    {
      "id": "uuid",
      "movie": {
        "id": "uuid",
        "title": "电影名称"
      },
      "progress": 1800,
      "duration": 7200,
      "last_watched_at": "2025-01-05T10:00:00Z"
    }
  ]
}
```

---

### 2. 更新观看进度

**POST** `/watch-history`

**请求体**:
```json
{
  "movie_id": "uuid",
  "progress": 1800,
  "duration": 7200
}
```

---

## 错误码

| 状态码 | 说明 |
|--------|------|
| 200 | 成功 |
| 201 | 创建成功 |
| 400 | 请求参数错误 |
| 401 | 未认证 |
| 403 | 无权限 |
| 404 | 资源不存在 |
| 500 | 服务器错误 |

---

## 认证说明

大部分 API 需要在 Header 中携带 JWT Token:

```
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

Token 有效期为 24 小时，过期后需要重新登录。
