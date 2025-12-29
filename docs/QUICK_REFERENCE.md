# 快速参考手册

## API vs WebSocket 速查表

| 场景 | 使用方式 | 说明 |
|------|---------|------|
| 用户登录 | REST API | POST /auth/login |
| 添加存储源 | REST API | POST /storage/sources |
| 启动目录监听 | REST API | POST /storage/sources/{id}/watch |
| 触发扫描 | REST API | POST /library/scan（返回 task_id） |
| 扫描进度 | WebSocket | 监听 scan_progress 事件 |
| 文件变化通知 | WebSocket | 监听 file_watch 事件 |
| 新影片入库 | WebSocket | 监听 media_added 事件 |
| 获取媒体列表 | REST API | GET /library/media |
| 播放进度同步 | WebSocket | 监听 play_sync 事件 |

---

## 常用 API 端点

### 认证
```bash
# 登录
POST /api/v1/auth/login
{
  "username": "user",
  "password": "pass"
}
```

### 存储源
```bash
# 添加 WebDAV
POST /api/v1/storage/sources
{
  "type": "webdav",
  "name": "我的WebDAV",
  "config": {
    "url": "https://dav.example.com",
    "username": "user",
    "password": "pass"
  }
}

# 启动监听
POST /api/v1/storage/sources/{id}/watch
{
  "paths": ["/movies"],
  "auto_scrape": true
}
```

### 媒体库
```bash
# 触发扫描
POST /api/v1/library/scan
{
  "source_ids": ["uuid"],
  "auto_scrape": true
}

# 获取媒体列表
GET /api/v1/library/media?type=movie&page=1&size=20

# 搜索
GET /api/v1/library/search?q=逃学威龙
```

### 合集
```bash
# 获取合集列表
GET /api/v1/collections

# 获取合集详情
GET /api/v1/collections/{id}

# 创建合集
POST /api/v1/collections
{
  "name": "逃学威龙系列",
  "media_ids": ["uuid1", "uuid2"]
}
```

---

## WebSocket 事件类型

### 连接
```javascript
const ws = new WebSocket('ws://localhost:8000/api/v1/ws?token=JWT_TOKEN');
```

### 监听事件
```javascript
ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  
  switch(data.type) {
    case 'scan_progress':
      // 扫描进度
      console.log(`扫描进度: ${data.data.progress}/${data.data.total}`);
      break;
      
    case 'file_watch':
      // 文件变化
      console.log(`检测到新文件: ${data.data.path}`);
      break;
      
    case 'media_added':
      // 新影片入库
      console.log(`新影片: ${data.data.title}`);
      showNotification(`《${data.data.title}》已入库`);
      break;
      
    case 'task_completed':
      // 任务完成
      console.log('扫描完成', data.data.summary);
      break;
  }
};
```

---

## 典型工作流程

### 1. 添加存储源并扫描

```
1. POST /storage/sources (添加存储源)
   ↓
2. POST /storage/sources/{id}/watch (启动监听)
   ↓
3. POST /library/scan (触发扫描)
   ↓
4. WebSocket: scan_progress (实时进度)
   ↓
5. WebSocket: scrape_progress (刮削进度)
   ↓
6. WebSocket: task_completed (完成通知)
```

### 2. 后台自动监听

```
1. 用户启用监听
   ↓
2. 服务端监听文件系统
   ↓
3. 检测到新文件
   ↓
4. WebSocket: file_watch (文件通知)
   ↓
5. 自动触发刮削
   ↓
6. WebSocket: scrape_progress (刮削进度)
   ↓
7. WebSocket: media_added (入库通知)
   ↓
8. 客户端显示通知 + 刷新列表
```

### 3. 浏览和播放

```
1. GET /library/media (获取列表)
   ↓
2. GET /library/media/{id} (获取详情)
   ↓
3. GET /play/media/{file_id}/stream (获取播放地址)
   ↓
4. 播放视频
   ↓
5. POST /play/progress (保存进度)
   ↓
6. WebSocket: play_sync (多端同步)
```

---

## 错误处理

### HTTP 错误码
| 错误码 | 说明 | 处理方式 |
|--------|------|---------|
| 400 | 请求参数错误 | 检查请求体格式 |
| 401 | 未认证 | 重新登录 |
| 403 | 无权限 | 检查用户权限 |
| 404 | 资源不存在 | 检查 ID 是否正确 |
| 500 | 服务器错误 | 稍后重试 |

### WebSocket 错误
```javascript
ws.onerror = (error) => {
  console.error('WebSocket 错误:', error);
};

ws.onclose = () => {
  console.log('连接断开，5秒后重连...');
  setTimeout(() => reconnect(), 5000);
};
```

---

## 性能优化建议

### API 调用
1. **使用分页**: 避免一次加载过多数据
2. **缓存结果**: 客户端缓存列表数据
3. **批量操作**: 合并多个请求

### WebSocket
1. **心跳保活**: 定期发送 ping 消息
2. **断线重连**: 自动重连机制
3. **消息去重**: 避免重复处理

### 扫描优化
1. **增量扫描**: 只扫描变化的文件
2. **并发控制**: 限制并发刮削数量
3. **缓存元数据**: 避免重复刮削

---

## 开发调试

### 测试 API
```bash
# 使用 curl
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"user","password":"pass"}'

# 使用 httpie
http POST localhost:8000/api/v1/auth/login \
  username=user password=pass
```

### 测试 WebSocket
```bash
# 使用 wscat
npm install -g wscat
wscat -c "ws://localhost:8000/api/v1/ws?token=YOUR_TOKEN"
```

### 查看日志
```bash
# 服务端日志
tail -f service/logs/app.log

# Docker 日志
docker-compose logs -f api
```

---

## 配置示例

### .env 配置
```bash
# 数据库
DATABASE_URL=postgres://user:pass@localhost/media_player

# JWT
JWT_SECRET=your-secret-key

# TMDB
TMDB_API_KEY=your-tmdb-key

# 115网盘
DRIVE_115_APP_ID=100195773
DRIVE_115_APP_KEY=52958b0586f0f2fdfb8d0d482d6b9861
```

### 客户端配置
```dart
// lib/core/config/app_config.dart
class AppConfig {
  static const String apiBaseUrl = 'http://localhost:8000/api/v1';
  static const String wsUrl = 'ws://localhost:8000/api/v1/ws';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
}
```

---

## 常见问题

### Q: WebSocket 频繁断开？
A: 检查网络稳定性，增加心跳间隔，实现自动重连。

### Q: 扫描速度慢？
A: 增加并发数，使用增量扫描，优化数据库查询。

### Q: 刮削失败？
A: 检查 TMDB API Key，检查网络连接，查看错误日志。

### Q: 文件监听不生效？
A: 检查路径权限，确认监听服务已启动，查看日志。

---

## 相关文档

- [API 设计文档](API_DESIGN.md)
- [实时通信架构](REALTIME_ARCHITECTURE.md)
- [技术栈详解](TECH_STACK.md)
- [开发计划](DEVELOPMENT_PLAN.md)
