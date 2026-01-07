# 存储源管理阶段

## 概述

实现存储源管理功能，让用户能够添加存储源、浏览文件、触发扫描和刮削，并实时查看进度。这是获取电影数据的关键功能。

## 当前状态

⚠️ **客户端界面完全缺失**

- ✅ 后端 API 已实现
- ❌ 客户端没有对应界面
- ❌ 用户无法添加存储源
- ❌ 用户无法触发扫描

## 用户故事

### 1. 查看存储源列表
**作为** 用户  
**我想要** 查看我添加的所有存储源  
**以便** 管理我的媒体文件来源

**验收标准**:
- [ ] 显示存储源列表（名称、类型、路径）
- [ ] 显示最后扫描时间
- [ ] 显示存储源状态（正常/错误）
- [ ] 支持下拉刷新
- [ ] 空状态提示"还没有存储源"

### 2. 添加存储源
**作为** 用户  
**我想要** 添加新的存储源  
**以便** 系统能够扫描我的电影文件

**验收标准**:
- [ ] 输入存储源名称
- [ ] 选择存储类型（本地/WebDAV/SMB/115）
- [ ] 根据类型显示不同的配置项
  - 本地：路径选择
  - WebDAV：URL、用户名、密码
  - SMB：服务器、共享名、用户名、密码
  - 115：Cookie
- [ ] 表单验证（必填项、格式检查）
- [ ] 保存成功后返回列表

### 3. 浏览文件目录
**作为** 用户  
**我想要** 浏览存储源中的文件和目录  
**以便** 选择要扫描的目录

**验收标准**:
- [ ] 显示当前路径
- [ ] 显示文件和目录列表
- [ ] 区分文件和目录（图标）
- [ ] 点击目录进入子目录
- [ ] 支持返回上级目录
- [ ] 显示文件大小和修改时间
- [ ] 选择目录后可以触发扫描

### 4. 触发扫描
**作为** 用户  
**我想要** 扫描选定的目录  
**以便** 系统能够发现电影文件

**验收标准**:
- [ ] 点击"扫描"按钮触发扫描
- [ ] 显示扫描任务创建成功提示
- [ ] 跳转到扫描进度页面
- [ ] 实时显示扫描进度（通过 WebSocket）
- [ ] 显示已扫描文件数量
- [ ] 显示发现的电影数量
- [ ] 扫描完成后显示结果

### 5. 查看扫描进度
**作为** 用户  
**我想要** 实时查看扫描和刮削进度  
**以便** 了解任务执行状态

**验收标准**:
- [ ] 显示当前任务状态（扫描中/刮削中/已完成）
- [ ] 显示进度百分比
- [ ] 显示当前处理的文件
- [ ] 显示已处理/总数
- [ ] 扫描完成后自动开始刮削
- [ ] 刮削完成后显示成功提示

### 6. 通知中心
**作为** 用户  
**我想要** 查看系统通知  
**以便** 了解扫描和刮削的完成情况

**验收标准**:
- [ ] 显示通知列表（标题、消息、时间）
- [ ] 区分已读/未读
- [ ] 点击通知跳转到相关页面
- [ ] 支持标记为已读
- [ ] 支持删除通知
- [ ] 实时接收新通知（WebSocket）

### 7. 目录管理
**作为** 用户  
**我想要** 管理已扫描的目录  
**以便** 控制哪些目录需要扫描

**验收标准**:
- [ ] 显示存储源下的所有扫描路径
- [ ] 支持添加新的扫描路径
- [ ] 支持取消某个扫描路径
- [ ] 取消路径时，级联删除该路径下的所有电影
- [ ] 显示每个路径下的电影数量
- [ ] 确认对话框（防止误删）

### 8. 文件监听和增量更新
**作为** 用户  
**我想要** 系统自动检测文件变化  
**以便** 新增的电影能自动入库

**验收标准**:
- [ ] 本地存储：实时监听文件变化
- [ ] 远程存储：定时轮询（每小时）
- [ ] 检测到新文件自动扫描和刮削
- [ ] 检测到删除文件自动标记删除
- [ ] 推送通知"发现 X 部新电影"
- [ ] 支持手动触发增量扫描

## 技术实现

### 服务端 API

#### 已实现
- ✅ `POST /storage-sources` - 创建存储源
- ✅ `GET /storage-sources` - 获取存储源列表
- ✅ `POST /scan/start` - 开始扫描

#### 需要补充
- [ ] `GET /storage-sources/:id/browse?path=xxx` - 文件浏览 API
- [ ] `GET /scan/tasks/:id` - 查询扫描任务状态
- [ ] `GET /notifications` - 获取通知列表
- [ ] `PUT /notifications/:id/read` - 标记通知为已读
- [ ] `DELETE /notifications/:id` - 删除通知
- [ ] `POST /scan-paths` - 添加扫描路径
- [ ] `GET /scan-paths?storage_source_id=xxx` - 获取扫描路径列表
- [ ] `DELETE /scan-paths/:id` - 删除扫描路径（级联删除电影）
- [ ] `POST /scan-paths/:id/incremental` - 触发增量扫描
- [ ] `POST /cloud115/auth` - 115 OAuth 认证
- [ ] `GET /cloud115/callback` - 115 OAuth 回调
- [ ] WebSocket `/ws` - 实时通知推送

### 客户端实现

#### 需要新增
- [ ] `StorageSourceProvider` - 存储源状态管理
- [ ] `ScanTaskProvider` - 扫描任务状态管理
- [ ] `ScanPathProvider` - 扫描路径状态管理
- [ ] `NotificationProvider` - 通知状态管理
- [ ] `WebSocketService` - WebSocket 连接服务
- [ ] `FileWatcherService` - 文件监听服务（后台）

#### 页面组件
- [ ] `StorageSourceListScreen` - 存储源列表页
- [ ] `AddStorageSourceScreen` - 添加存储源页
- [ ] `Cloud115AuthScreen` - 115 OAuth 授权页
- [ ] `FileBrowserScreen` - 文件浏览器页
- [ ] `ScanPathManagementScreen` - 扫描路径管理页
- [ ] `ScanProgressScreen` - 扫描进度页
- [ ] `NotificationCenterScreen` - 通知中心页

#### 自定义组件
- [ ] `StorageSourceCard` - 存储源卡片
- [ ] `ScanPathItem` - 扫描路径列表项
- [ ] `FileListItem` - 文件列表项
- [ ] `ProgressIndicator` - 进度指示器
- [ ] `NotificationItem` - 通知列表项
- [ ] `DeleteConfirmDialog` - 删除确认对话框

## 数据库设计

### 需要新增的表

```sql
-- 扫描路径表（记录用户选择的扫描目录）
CREATE TABLE scan_paths (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    path TEXT NOT NULL COMMENT '扫描的目录路径',
    is_active BOOLEAN DEFAULT true COMMENT '是否启用',
    movie_count INTEGER DEFAULT 0 COMMENT '该路径下的电影数量',
    last_scan_at TIMESTAMPTZ COMMENT '最后扫描时间',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, storage_source_id, path)
);

CREATE INDEX idx_scan_paths_user_id ON scan_paths(user_id);
CREATE INDEX idx_scan_paths_storage_source ON scan_paths(storage_source_id);
CREATE INDEX idx_scan_paths_is_active ON scan_paths(user_id, is_active) WHERE is_active = true;

-- 通知表
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL COMMENT '通知类型: scan_started, scan_completed, scraping_progress, scraping_completed, files_added, files_removed',
    title TEXT NOT NULL COMMENT '通知标题',
    message TEXT COMMENT '通知消息',
    data JSONB COMMENT '额外数据（如任务 ID、进度等）',
    is_read BOOLEAN DEFAULT false COMMENT '是否已读',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(user_id, is_read) WHERE is_read = false;
CREATE INDEX idx_notifications_created_at ON notifications(user_id, created_at DESC);

-- user_movie_files 表添加扫描路径关联
ALTER TABLE user_movie_files ADD COLUMN scan_path_id UUID REFERENCES scan_paths(id) ON DELETE CASCADE;
ALTER TABLE user_movie_files ADD COLUMN is_deleted BOOLEAN DEFAULT false COMMENT '软删除标记';
CREATE INDEX idx_user_movie_files_scan_path ON user_movie_files(scan_path_id);
CREATE INDEX idx_user_movie_files_is_deleted ON user_movie_files(user_id, is_deleted) WHERE is_deleted = false;

-- storage_sources 表添加 115 认证信息
ALTER TABLE storage_sources ADD COLUMN access_token TEXT COMMENT '115 Access Token';
ALTER TABLE storage_sources ADD COLUMN refresh_token TEXT COMMENT '115 Refresh Token';
ALTER TABLE storage_sources ADD COLUMN token_expires_at TIMESTAMPTZ COMMENT 'Token 过期时间';
```

## WebSocket 架构

### 服务端
```rust
// WebSocket 连接管理
pub struct WebSocketManager {
    channels: Arc<Mutex<HashMap<Uuid, broadcast::Sender<Notification>>>>,
}

// 发送通知
pub async fn send_notification(&self, user_id: Uuid, notification: Notification) {
    // 1. 保存到数据库
    self.save_notification(&notification).await;
    
    // 2. 通过 WebSocket 推送
    if let Some(tx) = self.channels.lock().await.get(&user_id) {
        tx.send(notification);
    }
}
```

### 客户端
```dart
// WebSocket 服务
class WebSocketService {
  WebSocketChannel? _channel;
  final _notificationController = StreamController<Notification>.broadcast();
  
  Stream<Notification> get notifications => _notificationController.stream;
  
  void connect(String token) {
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://localhost:8000/ws'),
    );
    
    _channel!.stream.listen((message) {
      final notification = Notification.fromJson(jsonDecode(message));
      _notificationController.add(notification);
    });
  }
}
```

## 扫描和刮削流程

### 完整流程
```
1. 用户添加存储源
   ↓
2. 用户浏览目录（通过服务端 API）
   ↓
3. 用户选择目录并点击"扫描"
   ↓
4. 客户端提交扫描请求
   POST /scan/start
   {
     "storage_source_id": "uuid",
     "scan_path": "/movies/Action"
   }
   ↓
5. 服务端创建扫描任务并返回任务 ID
   ↓
6. 客户端跳转到扫描进度页面
   ↓
7. 服务端异步执行扫描
   - 递归遍历所有子目录
   - 找到所有视频文件
   - 解析文件名
   - 创建电影记录
   - 通过 WebSocket 推送进度
   ↓
8. 扫描完成后，自动触发刮削
   - 多线程并发刮削
   - 调用 TMDB API
   - 下载海报
   - 更新电影元数据
   - 通过 WebSocket 推送进度
   ↓
9. 刮削完成，发送完成通知
   ↓
10. 客户端显示完成提示，刷新电影列表
```

## 开发顺序

### 第一步：数据库表设计
1. 创建 `scan_paths` 表
2. 创建 `notifications` 表
3. 修改 `user_movie_files` 表（添加 `scan_path_id` 和 `is_deleted`）
4. 修改 `storage_sources` 表（添加 115 认证字段）

### 第二步：115 OAuth 认证
1. 实现 115 OAuth 授权流程
2. 创建授权页面和回调处理
3. 存储 Access Token 和 Refresh Token
4. 测试 115 API 调用

### 第三步：WebSocket 基础设施
1. 服务端实现 WebSocket 连接管理
2. 创建通知 API
3. 客户端实现 WebSocket 服务
4. 测试实时通知推送

### 第四步：文件浏览 API
1. 实现统一的文件浏览接口
2. 支持本地存储
3. 支持 WebDAV
4. 支持 115（使用 OAuth Token）
5. 测试文件浏览功能

### 第五步：扫描路径管理
1. 实现扫描路径 CRUD API
2. 实现级联删除逻辑
3. 创建扫描路径管理页面
4. 测试添加和删除路径

### 第六步：存储源管理界面
1. 创建存储源列表页
2. 创建添加存储源页（支持 115 OAuth）
3. 实现表单验证和提交
4. 测试添加和列表功能

### 第七步：文件浏览器
1. 创建文件浏览器组件
2. 实现目录导航
3. 实现文件选择
4. 测试浏览功能

### 第八步：扫描进度
1. 创建扫描进度页面
2. 实现进度显示
3. 连接 WebSocket 接收实时更新
4. 测试扫描流程

### 第九步：文件监听服务
1. 实现本地文件监听（notify crate）
2. 实现远程存储轮询
3. 实现增量扫描逻辑
4. 测试文件变化检测

### 第十步：通知中心
1. 创建通知中心页面
2. 实现通知列表
3. 实现已读/删除功能
4. 测试通知功能

## 完成标准

- [ ] 用户可以通过 115 OAuth 添加存储源
- [ ] 用户可以添加本地/WebDAV 存储源
- [ ] 用户可以浏览文件目录
- [ ] 用户可以添加扫描路径
- [ ] 用户可以取消扫描路径（级联删除电影）
- [ ] 用户可以触发扫描
- [ ] 实时显示扫描进度
- [ ] 实时显示刮削进度
- [ ] 本地存储自动监听文件变化
- [ ] 远程存储定时检测文件变化
- [ ] 新增文件自动扫描和刮削
- [ ] 删除文件自动标记删除
- [ ] 扫描完成后自动刷新电影列表
- [ ] 通知中心正常工作
- [ ] WebSocket 连接稳定
- [ ] 所有页面无编译错误
- [ ] UI 符合设计规范

## 验收方式

用户通过客户端（http://localhost:8080）自行验收功能：

### 基础功能验收
1. 进入存储源管理页面
2. 添加一个本地存储源
3. 浏览文件目录
4. 选择包含电影的目录并添加为扫描路径
5. 触发扫描
6. 查看扫描进度
7. 等待刮削完成
8. 查看通知中心
9. 返回首页查看新添加的电影

### 115 OAuth 验收
1. 添加 115 存储源
2. 跳转到 115 授权页面
3. 授权后返回应用
4. 浏览 115 云盘文件
5. 选择目录并扫描

### 目录管理验收
1. 查看存储源下的所有扫描路径
2. 查看每个路径下的电影数量
3. 取消某个子目录的扫描
4. 确认该目录下的电影被删除
5. 播放历史保留（可选）

### 文件监听验收
1. 在已扫描的本地目录中添加新电影文件
2. 等待系统自动检测（实时或几秒内）
3. 查看通知"发现 X 部新电影"
4. 等待自动刮削完成
5. 在电影列表中看到新电影

6. 删除某个电影文件
7. 等待系统自动检测
8. 确认电影被标记删除（不再显示）

### 远程存储增量扫描验收
1. 添加 WebDAV/115 存储源
2. 扫描完成后，在远程存储中添加新文件
3. 手动触发增量扫描或等待定时轮询
4. 查看新文件被检测并入库

## 注意事项

1. **115 OAuth 认证**：
   - AppID: `100195773`
   - AppKey: `52958b0586f0f2fdfb8d0d482d6b9861`
   - 使用标准 OAuth 2.0 授权码模式
   - Token 需要定期刷新

2. **文件浏览**: 统一由服务端提供 API，客户端不直接访问文件系统

3. **WebSocket 必需**: 扫描和刮削是长时间异步任务，必须实时推送通知

4. **多级嵌套目录**: 服务端递归遍历，异步多线程并发刮削

5. **软删除策略**: 
   - 取消扫描路径时，标记电影为 `is_deleted = true`
   - 保留播放历史（用户可能想保留观看记录）
   - 提供"清理已删除"功能让用户手动硬删除

6. **文件监听性能**:
   - 本地存储：使用 `notify` crate 实时监听
   - 远程存储：定时轮询（建议每小时一次）
   - 大量文件变化时，批量处理避免频繁通知

7. **级联删除逻辑**:
   - 删除扫描路径 → 软删除该路径下所有电影
   - 删除存储源 → 删除所有扫描路径 → 软删除所有电影
   - 用户删除 → 硬删除所有数据（CASCADE）

8. **错误处理**: 
   - 扫描失败、刮削失败都要有明确的错误提示
   - 115 Token 过期要提示重新授权
   - 网络错误要支持重试

9. **性能优化**: 
   - 大量文件扫描时要控制并发数，避免系统卡顿
   - 刮削限制并发数（建议 5 个）
   - 文件监听使用防抖，避免频繁触发

10. **数据一致性**:
    - 扫描路径和电影文件的关联要准确
    - 取消路径时要确保所有相关电影都被处理
    - 软删除的电影不应该出现在列表中（查询时过滤 `is_deleted = false`）

详细架构设计见：`docs/STORAGE_ARCHITECTURE.md`
