# 合集功能设计文档

## 功能概述

合集功能用于将系列影片（如"逃学威龙三部曲"、"漫威电影宇宙"）聚合在一起，方便用户浏览和连续观看。

## 核心特性

### 1. 自动识别合集
- 基于 TMDB collection 信息自动创建
- 扫描时自动关联到合集
- 智能识别系列影片

### 2. 手动管理合集
- 创建自定义合集
- 添加/移除影片
- 调整影片顺序
- 编辑合集信息

### 3. 合集展示
- 首页合集入口
- 合集列表页（海报墙）
- 合集详情页
- 合集内影片列表

### 4. 合集播放
- 连续播放合集内影片
- 记住播放进度
- 自动播放下一部

## 数据模型

### collections 表
```sql
CREATE TABLE collections (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,           -- 合集名称
    description TEXT,                      -- 合集描述
    poster VARCHAR(255),                   -- 海报
    backdrop VARCHAR(255),                 -- 背景图
    tmdb_collection_id INTEGER,            -- TMDB 合集 ID
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);
```

### collection_media 表（关联表）
```sql
CREATE TABLE collection_media (
    id UUID PRIMARY KEY,
    collection_id UUID REFERENCES collections(id),
    media_id UUID REFERENCES media(id),
    order_num INTEGER NOT NULL DEFAULT 0,  -- 排序
    created_at TIMESTAMP,
    UNIQUE(collection_id, media_id)
);
```

## 业务流程

### 1. 自动识别流程

```
扫描影片
    ↓
刮削 TMDB 信息
    ↓
检查是否有 collection 信息
    ↓
是 → 查询数据库是否已有该合集
    ↓
    否 → 创建新合集
    ↓
    是 → 使用已有合集
    ↓
建立影片-合集关联
    ↓
更新合集海报等信息
```

### 2. 手动创建流程

```
用户点击"创建合集"
    ↓
输入合集名称、描述
    ↓
选择影片
    ↓
调整影片顺序
    ↓
保存合集
    ↓
生成合集海报（取第一部影片海报）
```

### 3. 合集展示流程

```
首页显示"合集"入口
    ↓
点击进入合集列表页
    ↓
显示所有合集（海报墙）
    ↓
点击合集卡片
    ↓
进入合集详情页
    ↓
显示合集信息 + 影片列表
    ↓
点击影片
    ↓
进入影片详情页
    ↓
点击播放
    ↓
开始播放（待实现）
```

## UI 设计

### 1. 首页合集入口

```
┌─────────────────────────────────────┐
│  首页                                │
├─────────────────────────────────────┤
│  最近观看                            │
│  [影片卡片] [影片卡片] [影片卡片]   │
│                                      │
│  合集 >                              │
│  [合集卡片] [合集卡片] [合集卡片]   │
│                                      │
│  电影                                │
│  [影片卡片] [影片卡片] [影片卡片]   │
└─────────────────────────────────────┘
```

### 2. 合集列表页

```
┌─────────────────────────────────────┐
│  ← 合集                    [搜索] ⚙  │
├─────────────────────────────────────┤
│                                      │
│  ┌────┐  ┌────┐  ┌────┐  ┌────┐   │
│  │海报│  │海报│  │海报│  │海报│   │
│  │    │  │    │  │    │  │    │   │
│  └────┘  └────┘  └────┘  └────┘   │
│  逃学威龙  漫威    速度与  哈利波特 │
│  3部      23部    9部     8部      │
│                                      │
│  ┌────┐  ┌────┐  ┌────┐  ┌────┐   │
│  │海报│  │海报│  │海报│  │海报│   │
│  │    │  │    │  │    │  │    │   │
│  └────┘  └────┘  └────┘  └────┘   │
│                                      │
└─────────────────────────────────────┘
```

### 3. 合集详情页

```
┌─────────────────────────────────────┐
│  ← 逃学威龙系列                      │
├─────────────────────────────────────┤
│  ┌──────────────────────────────┐  │
│  │                               │  │
│  │      [背景图/海报]            │  │
│  │                               │  │
│  │  逃学威龙系列                 │  │
│  │  周星驰经典喜剧三部曲         │  │
│  │  3部影片                      │  │
│  └──────────────────────────────┘  │
│                                      │
│  影片列表                            │
│  ┌────────────────────────────┐    │
│  │ 1. 逃学威龙 (1991)          │    │
│  │    [海报] 8.5分 100分钟     │    │
│  └────────────────────────────┘    │
│  ┌────────────────────────────┐    │
│  │ 2. 逃学威龙2 (1992)         │    │
│  │    [海报] 8.3分 105分钟     │    │
│  └────────────────────────────┘    │
│  ┌────────────────────────────┐    │
│  │ 3. 逃学威龙3龙过鸡年 (1993) │    │
│  │    [海报] 7.8分 95分钟      │    │
│  └────────────────────────────┘    │
│                                      │
│  [全部播放]  [编辑合集]             │
└─────────────────────────────────────┘
```

### 4. 影片详情页（显示所属合集）

```
┌─────────────────────────────────────┐
│  ← 逃学威龙                          │
├─────────────────────────────────────┤
│  [海报]  逃学威龙 (1991)             │
│          8.5分 | 喜剧 动作           │
│          100分钟                     │
│                                      │
│  所属合集                            │
│  ┌────────────────────────────┐    │
│  │ 逃学威龙系列 (3部) >        │    │
│  └────────────────────────────┘    │
│                                      │
│  剧情简介                            │
│  周星驰饰演的警察卧底到学校...      │
│                                      │
│  [播放]  [收藏]  [分享]             │
└─────────────────────────────────────┘
```

## API 设计

### 1. 获取合集列表
```
GET /api/v1/collections?page=1&size=20
```

### 2. 获取合集详情
```
GET /api/v1/collections/{id}
```

### 3. 创建合集
```
POST /api/v1/collections
{
  "name": "逃学威龙系列",
  "description": "周星驰经典喜剧",
  "media_ids": ["uuid1", "uuid2", "uuid3"]
}
```

### 4. 添加影片到合集
```
POST /api/v1/collections/{id}/media
{
  "media_id": "uuid",
  "order": 4
}
```

### 5. 自动识别合集
```
POST /api/v1/collections/auto-detect
```

## 实现要点

### 服务端（Rust）

#### 1. 合集服务
```rust
pub struct CollectionService {
    db: PgPool,
    tmdb_client: TmdbClient,
}

impl CollectionService {
    // 自动识别合集
    pub async fn auto_detect_collections(&self) -> Result<Vec<Collection>> {
        // 1. 查询所有有 tmdb_collection_id 的影片
        // 2. 按 collection_id 分组
        // 3. 为每个 collection 创建合集记录
        // 4. 建立关联关系
    }
    
    // 创建合集
    pub async fn create_collection(&self, req: CreateCollectionRequest) -> Result<Collection> {
        // 1. 创建合集记录
        // 2. 建立影片关联
        // 3. 生成海报
    }
    
    // 获取合集详情
    pub async fn get_collection_detail(&self, id: Uuid) -> Result<CollectionDetail> {
        // 1. 查询合集信息
        // 2. 查询关联的影片列表
        // 3. 按 order_num 排序
    }
}
```

#### 2. TMDB 集成
```rust
pub struct TmdbClient {
    client: reqwest::Client,
    api_key: String,
}

impl TmdbClient {
    // 获取影片信息（包含 collection）
    pub async fn get_movie(&self, tmdb_id: i32) -> Result<TmdbMovie> {
        // 返回包含 belongs_to_collection 字段
    }
    
    // 获取合集信息
    pub async fn get_collection(&self, collection_id: i32) -> Result<TmdbCollection> {
        // 获取合集详细信息
    }
}
```

### 客户端（Flutter）

#### 1. 合集列表页
```dart
class CollectionsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('合集')),
      body: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _getCrossAxisCount(context),
          childAspectRatio: 0.7,
        ),
        itemBuilder: (context, index) {
          return CollectionCard(collection: collections[index]);
        },
      ),
    );
  }
}
```

#### 2. 合集详情页
```dart
class CollectionDetailScreen extends ConsumerWidget {
  final String collectionId;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionDetailProvider(collectionId));
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: collection.backdrop,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: CollectionInfo(collection: collection),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return MediaListItem(media: collection.media[index]);
              },
              childCount: collection.media.length,
            ),
          ),
        ],
      ),
    );
  }
}
```

## 测试用例

### 1. 自动识别测试
- 扫描包含系列影片的目录
- 验证合集自动创建
- 验证影片正确关联

### 2. 手动创建测试
- 创建自定义合集
- 添加影片
- 调整顺序
- 验证保存成功

### 3. 展示测试
- 首页显示合集入口
- 合集列表正确展示
- 合集详情正确显示
- 影片列表按顺序排列

## 优化建议

### 1. 性能优化
- 合集列表分页加载
- 海报图片懒加载
- 缓存合集信息

### 2. 用户体验
- 合集卡片显示影片数量
- 支持合集搜索
- 支持合集排序（按名称、创建时间、影片数量）

### 3. 高级功能
- 合集推荐
- 合集分享
- 合集导出/导入
- 合集统计（总时长、总评分）

## 参考案例

- **Plex**: 自动识别 TMDB collection
- **Jellyfin**: 合集展示和管理
- **Emby**: 合集播放列表
- **网易爆米花**: 系列影片聚合（参考但增强）
