# 实时通信架构设计

## 概述

系统采用 **REST API + WebSocket** 混合架构：
- **REST API**: 处理常规请求/响应操作
- **WebSocket**: 处理实时推送、长时间任务进度、文件监听通知

---

## API vs WebSocket 使用场景

### 使用 REST API 的场景

#### 1. 一次性操作（请求-响应模式）
- ✅ 用户登录/注册
- ✅ 添加存储源
- ✅ 删除存储源
- ✅ 获取媒体列表
- ✅ 获取媒体详情
- ✅ 手动匹配影片
- ✅ 创建合集
- ✅ 收藏/取消收藏

#### 2. 触发异步任务（返回任务ID）
- ✅ 触发扫描刮削（返回 task_id）
- ✅ 触发目录监听（返回 watch_id）
- ✅ 批量操作

**示例**:
```http
POST /api/v1/library/scan
{
  "source_ids": ["uuid1", "uuid2"],
  "paths": ["/115原盘", "/webdav/movies"]
}

Response:
{
  "code": 200,
  "data": {
    "task_id": "scan-uuid-123",
    "status": "started"
  }
}
```

### 使用 WebSocket 的场景

#### 1. 实时进度推送
- ✅ 扫描进度（文件数、当前文件）
- ✅ 刮削进度（已完成/总数）
- ✅ 下载进度（海报、NFO）

#### 2. 文件系统监听通知
- ✅ 新文件添加通知
- ✅ 文件删除通知
- ✅ 文件修改通知

#### 3. 多端同步
- ✅ 播放进度同步
- ✅ 收藏同步
- ✅ 观看历史同步

#### 4. 系统通知
- ✅ 新影片入库通知
- ✅ 刮削完成通知
- ✅ 错误提醒

---

## 目录监听与刮削流程

### 场景 1: 用户主动触发扫描

```
用户勾选目录 → 点击"扫描"
    ↓
[REST API] POST /library/scan
    ↓
服务端创建扫描任务，返回 task_id
    ↓
[WebSocket] 推送扫描进度
    ↓
扫描完成 → 触发刮削
    ↓
[WebSocket] 推送刮削进度
    ↓
刮削完成 → 生成 NFO
    ↓
[WebSocket] 推送完成通知
    ↓
客户端显示 Toast: "已添加 10 部新影片"
```

### 场景 2: 后台自动监听（被动式）

```
用户启用目录监听
    ↓
[REST API] POST /storage/sources/{id}/watch
{
  "paths": ["/115原盘"],
  "auto_scrape": true
}
    ↓
服务端启动文件监听器（inotify/FSEvents）
    ↓
检测到新文件
    ↓
[WebSocket] 推送通知: "检测到新文件"
    ↓
自动触发刮削
    ↓
[WebSocket] 推送刮削进度
    ↓
刮削完成
    ↓
[WebSocket] 推送通知: "《电影名》已入库"
    ↓
客户端显示通知 + 更新媒体库列表
```

---

## WebSocket 消息协议

### 连接建立
```
WS /api/v1/ws?token=jwt_token
```

### 消息格式

#### 通用格式
```json
{
  "type": "message_type",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {}
}
```

### 消息类型

#### 1. 扫描进度 (scan_progress)
```json
{
  "type": "scan_progress",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "scan-uuid-123",
    "status": "scanning",
    "progress": 45,
    "total": 100,
    "current_file": "/115原盘/电影/movie.mp4",
    "found_files": 45
  }
}
```

#### 2. 刮削进度 (scrape_progress)
```json
{
  "type": "scrape_progress",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "scrape-uuid-456",
    "status": "scraping",
    "progress": 30,
    "total": 100,
    "current_media": "逃学威龙",
    "success": 28,
    "failed": 2
  }
}
```

#### 3. 文件监听通知 (file_watch)
```json
{
  "type": "file_watch",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "event": "created",  // created | deleted | modified
    "source_id": "uuid",
    "source_name": "115原盘",
    "path": "/115原盘/电影/新电影.mp4",
    "size": 1024000000
  }
}
```

#### 4. 新影片入库通知 (media_added)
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

#### 5. 任务完成通知 (task_completed)
```json
{
  "type": "task_completed",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "task_id": "scan-uuid-123",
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

#### 6. 播放进度同步 (play_sync)
```json
{
  "type": "play_sync",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "user_id": "uuid",
    "media_id": "uuid",
    "progress": 120,
    "duration": 7200,
    "device": "iPhone 15"
  }
}
```

#### 7. 错误通知 (error)
```json
{
  "type": "error",
  "timestamp": "2024-01-01T00:00:00Z",
  "data": {
    "code": "SCRAPE_FAILED",
    "message": "刮削失败: 网络超时",
    "details": {
      "media": "电影名",
      "retry_count": 3
    }
  }
}
```

---

## 服务端实现

### 1. 文件监听服务

```rust
use notify::{Watcher, RecursiveMode, Event};
use tokio::sync::broadcast;

pub struct FileWatchService {
    watcher: RecommendedWatcher,
    event_tx: broadcast::Sender<FileEvent>,
}

impl FileWatchService {
    pub async fn watch_directory(&mut self, path: &Path, source_id: Uuid) -> Result<()> {
        // 使用 notify 库监听文件系统变化
        self.watcher.watch(path, RecursiveMode::Recursive)?;
        
        // 监听到变化后发送事件
        let event_tx = self.event_tx.clone();
        tokio::spawn(async move {
            // 处理文件事件
            match event.kind {
                EventKind::Create(_) => {
                    // 新文件创建
                    event_tx.send(FileEvent::Created { path, source_id })?;
                    
                    // 自动触发刮削
                    if auto_scrape_enabled {
                        scraper_service.scrape_file(path).await?;
                    }
                }
                EventKind::Remove(_) => {
                    // 文件删除
                    event_tx.send(FileEvent::Deleted { path, source_id })?;
                }
                _ => {}
            }
        });
        
        Ok(())
    }
}
```

### 2. WebSocket 管理器

```rust
use axum::extract::ws::{WebSocket, Message};
use tokio::sync::broadcast;

pub struct WebSocketManager {
    clients: Arc<RwLock<HashMap<Uuid, WebSocketClient>>>,
    event_rx: broadcast::Receiver<SystemEvent>,
}

impl WebSocketManager {
    pub async fn handle_connection(&self, socket: WebSocket, user_id: Uuid) {
        let (mut sender, mut receiver) = socket.split();
        
        // 订阅系统事件
        let mut event_rx = self.event_rx.resubscribe();
        
        // 发送事件到客户端
        tokio::spawn(async move {
            while let Ok(event) = event_rx.recv().await {
                let message = serde_json::to_string(&event).unwrap();
                sender.send(Message::Text(message)).await.ok();
            }
        });
        
        // 接收客户端消息
        while let Some(Ok(msg)) = receiver.next().await {
            // 处理客户端发送的消息（如心跳）
        }
    }
    
    // 广播消息给所有客户端
    pub async fn broadcast(&self, event: SystemEvent) {
        self.event_tx.send(event).ok();
    }
    
    // 发送给特定用户
    pub async fn send_to_user(&self, user_id: Uuid, event: SystemEvent) {
        if let Some(client) = self.clients.read().await.get(&user_id) {
            client.send(event).await.ok();
        }
    }
}
```

### 3. 扫描任务管理

```rust
pub struct ScanTask {
    id: Uuid,
    source_ids: Vec<Uuid>,
    status: TaskStatus,
    progress: Arc<RwLock<ScanProgress>>,
}

impl ScanTask {
    pub async fn execute(&mut self, ws_manager: Arc<WebSocketManager>) -> Result<()> {
        let total_files = self.count_files().await?;
        
        for (index, file) in self.scan_files().enumerate() {
            // 更新进度
            {
                let mut progress = self.progress.write().await;
                progress.current = index + 1;
                progress.total = total_files;
                progress.current_file = file.path.clone();
            }
            
            // 推送进度
            ws_manager.broadcast(SystemEvent::ScanProgress {
                task_id: self.id,
                progress: self.progress.read().await.clone(),
            }).await;
            
            // 处理文件
            self.process_file(file).await?;
        }
        
        // 完成通知
        ws_manager.broadcast(SystemEvent::TaskCompleted {
            task_id: self.id,
            summary: self.get_summary(),
        }).await;
        
        Ok(())
    }
}
```

---

## 客户端实现

### 1. WebSocket 连接管理

```dart
class WebSocketService {
  WebSocket? _socket;
  final _eventController = StreamController<WebSocketEvent>.broadcast();
  
  Stream<WebSocketEvent> get events => _eventController.stream;
  
  Future<void> connect(String token) async {
    final uri = Uri.parse('ws://localhost:8000/api/v1/ws?token=$token');
    _socket = await WebSocket.connect(uri.toString());
    
    _socket!.listen(
      (message) {
        final event = WebSocketEvent.fromJson(jsonDecode(message));
        _eventController.add(event);
      },
      onError: (error) => _handleError(error),
      onDone: () => _reconnect(),
    );
  }
  
  void _reconnect() async {
    await Future.delayed(Duration(seconds: 5));
    connect(_currentToken);
  }
}
```

### 2. 监听特定事件

```dart
class LibraryScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wsService = ref.watch(webSocketServiceProvider);
    
    // 监听新影片入库
    useEffect(() {
      final subscription = wsService.events
          .where((event) => event.type == 'media_added')
          .listen((event) {
            final data = event.data as MediaAddedData;
            
            // 显示通知
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('《${data.title}》已入库'),
                action: SnackBarAction(
                  label: '查看',
                  onPressed: () => _navigateToDetail(data.mediaId),
                ),
              ),
            );
            
            // 刷新列表
            ref.refresh(mediaListProvider);
          });
      
      return () => subscription.cancel();
    }, []);
    
    return Scaffold(/* ... */);
  }
}
```

### 3. 扫描进度显示

```dart
class ScanProgressDialog extends ConsumerWidget {
  final String taskId;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wsService = ref.watch(webSocketServiceProvider);
    
    return StreamBuilder<WebSocketEvent>(
      stream: wsService.events
          .where((e) => e.type == 'scan_progress' && e.data.taskId == taskId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return CircularProgressIndicator();
        
        final progress = snapshot.data!.data as ScanProgressData;
        
        return AlertDialog(
          title: Text('扫描中...'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: progress.progress / progress.total,
              ),
              SizedBox(height: 16),
              Text('${progress.progress} / ${progress.total}'),
              Text(progress.currentFile, style: TextStyle(fontSize: 12)),
            ],
          ),
        );
      },
    );
  }
}
```

---

## API 设计补充

### 1. 启动目录监听
```http
POST /api/v1/storage/sources/{id}/watch

Request:
{
  "paths": ["/115原盘", "/115原盘/电影"],
  "auto_scrape": true,
  "recursive": true
}

Response:
{
  "code": 200,
  "data": {
    "watch_id": "watch-uuid-123",
    "status": "active",
    "watching_paths": ["/115原盘"]
  }
}
```

### 2. 停止目录监听
```http
DELETE /api/v1/storage/sources/{id}/watch/{watch_id}
```

### 3. 获取监听状态
```http
GET /api/v1/storage/sources/{id}/watch

Response:
{
  "code": 200,
  "data": {
    "watches": [
      {
        "watch_id": "uuid",
        "paths": ["/115原盘"],
        "status": "active",
        "auto_scrape": true,
        "created_at": "2024-01-01T00:00:00Z"
      }
    ]
  }
}
```

### 4. 手动触发扫描
```http
POST /api/v1/library/scan

Request:
{
  "source_ids": ["uuid1", "uuid2"],
  "paths": ["/115原盘"],
  "force": false,
  "auto_scrape": true
}

Response:
{
  "code": 200,
  "data": {
    "task_id": "scan-uuid-123",
    "status": "started",
    "estimated_time": 300
  }
}
```

---

## 总结

### REST API 使用场景
- ✅ CRUD 操作
- ✅ 查询数据
- ✅ 触发任务（返回 task_id）
- ✅ 配置管理

### WebSocket 使用场景
- ✅ 实时进度推送
- ✅ 文件监听通知
- ✅ 多端同步
- ✅ 系统通知
- ✅ 被动式消息提示

### 最佳实践
1. **任务触发用 API，进度推送用 WebSocket**
2. **客户端主动请求用 API，服务端主动推送用 WebSocket**
3. **WebSocket 断线自动重连**
4. **重要操作（如删除）用 API 确保可靠性**
5. **通知类消息用 WebSocket 提升用户体验**
