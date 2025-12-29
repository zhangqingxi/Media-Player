# NFO 文件格式说明

NFO（Info）文件是 Kodi/Plex/Emby 等媒体中心使用的元数据文件格式，用于存储影片信息。

## 电影 NFO 格式

### 文件命名
```
电影名称.nfo
例如: 逃学威龙 (1991).nfo
```

### XML 结构

```xml
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<movie>
    <title>逃学威龙</title>
    <originaltitle>Fight Back to School</originaltitle>
    <sorttitle>逃学威龙</sorttitle>
    <rating>8.5</rating>
    <year>1991</year>
    <plot>周星驰饰演的警察卧底到学校调查案件的喜剧故事。</plot>
    <outline>周星驰经典喜剧</outline>
    <runtime>100</runtime>
    <thumb aspect="poster">https://image.tmdb.org/t/p/original/poster.jpg</thumb>
    <thumb aspect="fanart">https://image.tmdb.org/t/p/original/backdrop.jpg</thumb>
    <mpaa>PG-13</mpaa>
    <playcount>0</playcount>
    <lastplayed></lastplayed>
    <id>12345</id>
    <tmdbid>12345</tmdbid>
    <imdbid>tt0101765</imdbid>
    <genre>喜剧</genre>
    <genre>动作</genre>
    <country>香港</country>
    <set>
        <name>逃学威龙系列</name>
        <overview>周星驰逃学威龙三部曲</overview>
    </set>
    <credits>陈嘉上</credits>
    <director>陈嘉上</director>
    <premiered>1991-07-18</premiered>
    <studio>嘉禾电影</studio>
    <trailer></trailer>
    <actor>
        <name>周星驰</name>
        <role>周星星</role>
        <thumb>https://image.tmdb.org/t/p/original/actor.jpg</thumb>
        <profile>https://www.themoviedb.org/person/123</profile>
    </actor>
    <actor>
        <name>张敏</name>
        <role>何老师</role>
        <thumb>https://image.tmdb.org/t/p/original/actor2.jpg</thumb>
    </actor>
    <fileinfo>
        <streamdetails>
            <video>
                <codec>h264</codec>
                <aspect>1.85</aspect>
                <width>1920</width>
                <height>1080</height>
                <durationinseconds>6000</durationinseconds>
            </video>
            <audio>
                <codec>aac</codec>
                <language>chi</language>
                <channels>2</channels>
            </audio>
            <subtitle>
                <language>chi</language>
            </subtitle>
        </streamdetails>
    </fileinfo>
</movie>
```

## 电视剧 NFO 格式

### 剧集 NFO (tvshow.nfo)
```xml
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<tvshow>
    <title>权力的游戏</title>
    <originaltitle>Game of Thrones</originaltitle>
    <rating>9.3</rating>
    <year>2011</year>
    <plot>改编自乔治·R·R·马丁的奇幻小说系列</plot>
    <runtime>60</runtime>
    <thumb aspect="poster">poster.jpg</thumb>
    <thumb aspect="banner">banner.jpg</thumb>
    <thumb aspect="fanart">fanart.jpg</thumb>
    <mpaa>TV-MA</mpaa>
    <id>1399</id>
    <tmdbid>1399</tmdbid>
    <imdbid>tt0944947</imdbid>
    <genre>剧情</genre>
    <genre>奇幻</genre>
    <premiered>2011-04-17</premiered>
    <studio>HBO</studio>
    <actor>
        <name>艾米莉亚·克拉克</name>
        <role>丹妮莉丝·坦格利安</role>
        <thumb>actor.jpg</thumb>
    </actor>
</tvshow>
```

### 单集 NFO (S01E01.nfo)
```xml
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<episodedetails>
    <title>凛冬将至</title>
    <showtitle>权力的游戏</showtitle>
    <rating>8.9</rating>
    <season>1</season>
    <episode>1</episode>
    <plot>史塔克家族发现异鬼的踪迹</plot>
    <runtime>62</runtime>
    <thumb>episode.jpg</thumb>
    <aired>2011-04-17</aired>
    <director>蒂姆·范·帕腾</director>
    <credits>大卫·贝尼奥夫</credits>
</episodedetails>
```

## 合集信息

合集信息通过 `<set>` 标签定义：

```xml
<set>
    <name>逃学威龙系列</name>
    <overview>周星驰逃学威龙三部曲</overview>
</set>
```

## NFO 文件生成规则

### 1. 自动生成
- 刮削完成后自动生成 NFO 文件
- 保存在影片文件同目录
- 文件名与影片文件名一致（扩展名改为 .nfo）

### 2. 导入已有 NFO
- 扫描时检测已有 NFO 文件
- 解析 NFO 内容导入数据库
- 优先使用 NFO 信息，避免重复刮削

### 3. 更新 NFO
- 手动编辑元数据后更新 NFO
- 重新刮削时覆盖 NFO

### 4. 合集处理
- 从 TMDB collection 信息生成合集
- 自动识别同系列影片
- 在 NFO 中记录合集关系

## 字段说明

| 字段 | 说明 | 必填 |
|------|------|------|
| title | 中文标题 | ✓ |
| originaltitle | 原始标题 | ✓ |
| year | 年份 | ✓ |
| rating | 评分 | ✓ |
| plot | 剧情简介 | ✓ |
| runtime | 时长（分钟） | ✓ |
| thumb | 海报/背景图 | ✓ |
| genre | 类型 | ✓ |
| director | 导演 | ✓ |
| actor | 演员 | ✓ |
| tmdbid | TMDB ID | ✓ |
| imdbid | IMDB ID | - |
| set | 合集信息 | - |
| premiered | 首映日期 | - |
| studio | 制片厂 | - |
| country | 国家 | - |

## 实现要点

### 服务端
1. **生成 NFO**
   - 刮削完成后调用 NFO 生成服务
   - 使用模板引擎生成 XML
   - 写入文件系统

2. **解析 NFO**
   - 使用 XML 解析器读取
   - 提取关键字段
   - 导入数据库

3. **合集识别**
   - 从 TMDB API 获取 collection 信息
   - 自动创建合集记录
   - 建立影片-合集关联

### 客户端
1. **NFO 管理界面**
   - 查看 NFO 内容
   - 手动编辑
   - 重新生成

2. **合集展示**
   - 首页合集入口
   - 合集列表页
   - 合集详情页
   - 合集内影片列表

## 参考资料

- [Kodi NFO 文件规范](https://kodi.wiki/view/NFO_files)
- [TMDB API 文档](https://developers.themoviedb.org/3)
- [Plex 元数据指南](https://support.plex.tv/articles/)
