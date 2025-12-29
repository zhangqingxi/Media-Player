# 代码规范与最佳实践

## 注释规范

### ✅ 好的注释

#### 1. 解释"为什么"，而不是"是什么"
```rust
// ❌ 不好：过度注释
let count = 0; // 初始化计数器为0

// ✅ 好：解释业务逻辑
// 限制并发刮削数量为5，避免 TMDB API 触发限流
let max_concurrent_scrapers = 5;
```

#### 2. 复杂业务逻辑的说明
```rust
// ✅ 好：解释复杂的业务规则
// 文件名解析规则：
// 1. 提取年份（1900-2099）
// 2. 提取季集信息（S01E01 或 1x01）
// 3. 移除特殊字符和分辨率标记
// 4. 返回清理后的标题
fn parse_filename(filename: &str) -> ParsedMedia {
    // 实现...
}
```

#### 3. 公共 API 的文档注释
```rust
/// 扫描指定存储源的媒体文件
/// 
/// # 参数
/// * `source_ids` - 要扫描的存储源 ID 列表
/// * `auto_scrape` - 是否自动触发刮削
/// 
/// # 返回
/// 返回扫描任务 ID，可用于查询进度
/// 
/// # 示例
/// ```
/// let task_id = scan_media(vec![source_id], true).await?;
/// ```
pub async fn scan_media(source_ids: Vec<Uuid>, auto_scrape: bool) -> Result<Uuid> {
    // 实现...
}
```

### ❌ 避免的注释

```rust
// ❌ AI 生成的废话注释
// This function does something important
// TODO: Implement this function
// NOTE: This is a helper function

// ❌ 重复代码的注释
let user = User::new(); // 创建新用户
user.save(); // 保存用户

// ❌ 注释掉的代码（应该删除）
// let old_method = do_something();
// return old_method;
```

---

## 架构设计原则

### 1. 低耦合 - 模块独立

#### ❌ 高耦合示例
```rust
// 不好：直接依赖具体实现
pub struct MediaService {
    tmdb_client: TmdbClient,  // 紧耦合到 TMDB
}

impl MediaService {
    pub async fn scrape(&self, title: &str) -> Result<Media> {
        self.tmdb_client.search(title).await  // 无法切换到其他数据源
    }
}
```

#### ✅ 低耦合示例
```rust
// 好：依赖抽象接口
#[async_trait]
pub trait MetadataProvider {
    async fn search(&self, title: &str) -> Result<Vec<MediaMetadata>>;
    async fn get_details(&self, id: &str) -> Result<MediaMetadata>;
}

pub struct MediaService {
    // 可以注入任何实现了 MetadataProvider 的提供者
    provider: Box<dyn MetadataProvider>,
}

impl MediaService {
    pub async fn scrape(&self, title: &str) -> Result<Media> {
        // 不关心具体是 TMDB 还是豆瓣
        let results = self.provider.search(title).await?;
        Ok(self.convert_to_media(results.first().unwrap()))
    }
}

// 可以轻松切换实现
struct TmdbProvider { /* ... */ }
struct DoubanProvider { /* ... */ }

impl MetadataProvider for TmdbProvider { /* ... */ }
impl MetadataProvider for DoubanProvider { /* ... */ }
```

### 2. 高复用 - 提取通用逻辑

#### ❌ 重复代码
```rust
// 不好：重复的错误处理
pub async fn get_movie(id: Uuid) -> Result<Movie> {
    match db.query_one("SELECT * FROM movies WHERE id = $1", &[&id]).await {
        Ok(row) => Ok(Movie::from_row(row)),
        Err(e) => {
            tracing::error!("Database error: {}", e);
            Err(AppError::DatabaseError(e.to_string()))
        }
    }
}

pub async fn get_tv_show(id: Uuid) -> Result<TvShow> {
    match db.query_one("SELECT * FROM tv_shows WHERE id = $1", &[&id]).await {
        Ok(row) => Ok(TvShow::from_row(row)),
        Err(e) => {
            tracing::error!("Database error: {}", e);
            Err(AppError::DatabaseError(e.to_string()))
        }
    }
}
```

#### ✅ 提取通用逻辑
```rust
// 好：通用的数据库查询封装
pub struct Repository<T> {
    pool: PgPool,
    _marker: PhantomData<T>,
}

impl<T: FromRow + Send + Unpin> Repository<T> {
    // 通用的查询方法，自动处理错误
    pub async fn find_by_id(&self, id: Uuid) -> Result<T> {
        sqlx::query_as("SELECT * FROM {table} WHERE id = $1")
            .bind(id)
            .fetch_one(&self.pool)
            .await
            .map_err(|e| {
                tracing::error!("Database query failed: {}", e);
                AppError::DatabaseError(e.to_string())
            })
    }
}

// 使用时非常简洁
let movie_repo = Repository::<Movie>::new(pool);
let movie = movie_repo.find_by_id(id).await?;

let tv_repo = Repository::<TvShow>::new(pool);
let tv_show = tv_repo.find_by_id(id).await?;
```

### 3. 单一职责 - 每个模块只做一件事

#### ❌ 职责混乱
```rust
// 不好：一个结构体做太多事情
pub struct MediaManager {
    db: PgPool,
    tmdb_client: TmdbClient,
    file_watcher: FileWatcher,
}

impl MediaManager {
    // 扫描文件
    pub async fn scan(&self) { /* ... */ }
    
    // 刮削元数据
    pub async fn scrape(&self) { /* ... */ }
    
    // 生成 NFO
    pub async fn generate_nfo(&self) { /* ... */ }
    
    // 监听文件变化
    pub async fn watch_files(&self) { /* ... */ }
    
    // 发送通知
    pub async fn notify(&self) { /* ... */ }
}
```

#### ✅ 职责分离
```rust
// 好：每个服务只负责一件事

// 文件扫描服务
pub struct ScanService {
    storage_client: Box<dyn StorageClient>,
}

impl ScanService {
    pub async fn scan_directory(&self, path: &Path) -> Result<Vec<FileInfo>> {
        // 只负责扫描文件
    }
}

// 元数据刮削服务
pub struct ScraperService {
    provider: Box<dyn MetadataProvider>,
}

impl ScraperService {
    pub async fn scrape(&self, file: &FileInfo) -> Result<MediaMetadata> {
        // 只负责刮削元数据
    }
}

// NFO 生成服务
pub struct NfoService;

impl NfoService {
    pub fn generate(&self, metadata: &MediaMetadata) -> Result<String> {
        // 只负责生成 NFO
    }
}

// 文件监听服务
pub struct FileWatchService {
    watcher: RecommendedWatcher,
}

impl FileWatchService {
    pub async fn watch(&mut self, path: &Path) -> Result<()> {
        // 只负责监听文件变化
    }
}

// 通知服务
pub struct NotificationService {
    ws_manager: Arc<WebSocketManager>,
}

impl NotificationService {
    pub async fn notify(&self, event: SystemEvent) -> Result<()> {
        // 只负责发送通知
    }
}
```

### 4. 依赖注入 - 便于测试和替换

#### ❌ 硬编码依赖
```rust
// 不好：直接创建依赖
pub struct MediaService;

impl MediaService {
    pub async fn scrape(&self, title: &str) -> Result<Media> {
        // 硬编码创建 TMDB 客户端
        let tmdb = TmdbClient::new("api_key");
        let result = tmdb.search(title).await?;
        Ok(result)
    }
}
```

#### ✅ 依赖注入
```rust
// 好：通过构造函数注入依赖
pub struct MediaService {
    scraper: Arc<ScraperService>,
    repository: Arc<MediaRepository>,
    nfo_service: Arc<NfoService>,
}

impl MediaService {
    // 构造函数注入所有依赖
    pub fn new(
        scraper: Arc<ScraperService>,
        repository: Arc<MediaRepository>,
        nfo_service: Arc<NfoService>,
    ) -> Self {
        Self {
            scraper,
            repository,
            nfo_service,
        }
    }
    
    pub async fn scrape_and_save(&self, title: &str) -> Result<Media> {
        // 使用注入的依赖
        let metadata = self.scraper.scrape(title).await?;
        let media = self.repository.save(metadata).await?;
        self.nfo_service.generate(&media).await?;
        Ok(media)
    }
}

// 使用时组装依赖
let scraper = Arc::new(ScraperService::new(tmdb_provider));
let repository = Arc::new(MediaRepository::new(pool));
let nfo_service = Arc::new(NfoService::new());

let media_service = MediaService::new(scraper, repository, nfo_service);
```

---

## 错误处理

### ✅ 统一的错误类型
```rust
// 定义应用级错误
#[derive(Debug, thiserror::Error)]
pub enum AppError {
    #[error("数据库错误: {0}")]
    Database(#[from] sqlx::Error),
    
    #[error("网络请求失败: {0}")]
    Network(#[from] reqwest::Error),
    
    #[error("文件不存在: {0}")]
    FileNotFound(String),
    
    #[error("刮削失败: {0}")]
    ScrapeFailed(String),
}

// 统一的 Result 类型
pub type Result<T> = std::result::Result<T, AppError>;

// 使用时非常简洁
pub async fn get_media(id: Uuid) -> Result<Media> {
    let media = repository.find_by_id(id).await?;  // 自动转换错误
    Ok(media)
}
```

---

## 异步编程最佳实践

### 1. 并发执行独立任务
```rust
// ❌ 串行执行（慢）
pub async fn scrape_multiple(titles: Vec<String>) -> Result<Vec<Media>> {
    let mut results = Vec::new();
    for title in titles {
        let media = scrape_one(title).await?;  // 等待每个完成
        results.push(media);
    }
    Ok(results)
}

// ✅ 并发执行（快）
pub async fn scrape_multiple(titles: Vec<String>) -> Result<Vec<Media>> {
    // 创建所有任务
    let tasks: Vec<_> = titles
        .into_iter()
        .map(|title| tokio::spawn(scrape_one(title)))
        .collect();
    
    // 等待所有任务完成
    let results = futures::future::join_all(tasks).await;
    
    // 处理结果
    results
        .into_iter()
        .map(|r| r.unwrap())
        .collect::<Result<Vec<_>>>()
}
```

### 2. 使用 Channel 进行任务分发
```rust
// 生产者-消费者模式
pub struct ScraperPool {
    workers: usize,
    task_tx: mpsc::Sender<ScrapeTask>,
}

impl ScraperPool {
    pub fn new(workers: usize) -> Self {
        let (task_tx, mut task_rx) = mpsc::channel(100);
        
        // 启动多个工作线程
        for _ in 0..workers {
            let mut rx = task_rx.clone();
            tokio::spawn(async move {
                while let Some(task) = rx.recv().await {
                    // 处理任务
                    process_task(task).await;
                }
            });
        }
        
        Self { workers, task_tx }
    }
    
    pub async fn submit(&self, task: ScrapeTask) -> Result<()> {
        self.task_tx.send(task).await?;
        Ok(())
    }
}
```

---

## 代码组织

### 项目结构
```
service/src/
├── main.rs                 # 程序入口
├── config.rs              # 配置管理
├── error.rs               # 错误定义
│
├── api/                   # HTTP API 层
│   ├── mod.rs
│   ├── handlers/          # 请求处理器
│   │   ├── auth.rs
│   │   ├── media.rs
│   │   └── storage.rs
│   └── middleware/        # 中间件
│       ├── auth.rs
│       └── logging.rs
│
├── service/               # 业务逻辑层
│   ├── mod.rs
│   ├── media_service.rs
│   ├── scraper_service.rs
│   ├── scan_service.rs
│   └── nfo_service.rs
│
├── repository/            # 数据访问层
│   ├── mod.rs
│   ├── media_repository.rs
│   └── user_repository.rs
│
├── model/                 # 数据模型
│   ├── mod.rs
│   ├── media.rs
│   └── user.rs
│
├── integration/           # 外部集成
│   ├── mod.rs
│   ├── tmdb.rs
│   ├── storage/
│   │   ├── webdav.rs
│   │   └── smb.rs
│   └── file_watch.rs
│
└── utils/                 # 工具函数
    ├── mod.rs
    ├── filename_parser.rs
    └── nfo_generator.rs
```

---

## 命名规范

### Rust
```rust
// 类型：大驼峰
struct MediaService { }
enum MediaType { }

// 函数/变量：蛇形命名
fn parse_filename() { }
let media_count = 0;

// 常量：大写蛇形
const MAX_RETRY_COUNT: u32 = 3;

// 生命周期：小写单字母
fn process<'a>(data: &'a str) { }
```

### Flutter/Dart
```dart
// 类：大驼峰
class MediaService { }

// 函数/变量：小驼峰
void parseFilename() { }
int mediaCount = 0;

// 常量：小驼峰
const int maxRetryCount = 3;

// 私有成员：下划线前缀
String _privateField;
```

---

## 性能优化

### 1. 避免不必要的克隆
```rust
// ❌ 不必要的克隆
fn process(data: String) {
    let copy = data.clone();  // 不需要
    println!("{}", copy);
}

// ✅ 使用引用
fn process(data: &str) {
    println!("{}", data);
}
```

### 2. 使用连接池
```rust
// ✅ 数据库连接池
let pool = PgPoolOptions::new()
    .max_connections(20)
    .connect(&database_url)
    .await?;

// ✅ HTTP 客户端复用
let client = reqwest::Client::builder()
    .pool_max_idle_per_host(10)
    .build()?;
```

### 3. 批量操作
```rust
// ❌ 逐个插入
for media in media_list {
    repository.insert(media).await?;
}

// ✅ 批量插入
repository.batch_insert(media_list).await?;
```

---

## 测试规范

### 单元测试
```rust
#[cfg(test)]
mod tests {
    use super::*;
    
    #[test]
    fn test_parse_filename() {
        let result = parse_filename("Movie.2024.1080p.mp4");
        assert_eq!(result.title, "Movie");
        assert_eq!(result.year, Some(2024));
    }
    
    #[tokio::test]
    async fn test_scrape_media() {
        let mock_provider = MockMetadataProvider::new();
        let service = ScraperService::new(Box::new(mock_provider));
        
        let result = service.scrape("Test Movie").await;
        assert!(result.is_ok());
    }
}
```

---

## 总结

### 核心原则
1. **注释解释"为什么"，代码展示"怎么做"**
2. **低耦合**：模块之间通过接口交互
3. **高复用**：提取通用逻辑，避免重复
4. **单一职责**：每个模块只做一件事
5. **依赖注入**：便于测试和替换实现
6. **错误处理**：统一的错误类型和处理方式
7. **性能优先**：并发、连接池、批量操作

### 代码审查清单
- [ ] 是否有过度注释或 AI 注释？
- [ ] 是否有重复代码可以提取？
- [ ] 模块之间是否低耦合？
- [ ] 是否遵循单一职责原则？
- [ ] 错误处理是否完善？
- [ ] 是否有性能问题？
- [ ] 命名是否清晰？
- [ ] 是否有测试覆盖？
