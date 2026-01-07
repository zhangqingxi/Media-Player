-- ============================================================================
-- 数据库初始化脚本
-- ============================================================================
-- 版本: 1.0.0
-- 日期: 2024-12-30
-- 说明: 整合所有表结构，使用共享媒体架构
-- ============================================================================

-- ============================================================================
-- 通用函数：自动更新 updated_at 字段
-- ============================================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- ============================================================================
-- 1. 用户表
-- ============================================================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar TEXT,
    role VARCHAR(20) NOT NULL DEFAULT 'user',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_created_at ON users(created_at);

COMMENT ON TABLE users IS '用户表';
COMMENT ON COLUMN users.id IS '用户ID（UUID）';
COMMENT ON COLUMN users.username IS '用户名（唯一）';
COMMENT ON COLUMN users.email IS '邮箱（唯一）';
COMMENT ON COLUMN users.password_hash IS '密码哈希（bcrypt）';
COMMENT ON COLUMN users.avatar IS '头像URL';
COMMENT ON COLUMN users.role IS '角色：user, admin';
COMMENT ON COLUMN users.created_at IS '创建时间';
COMMENT ON COLUMN users.updated_at IS '更新时间';

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 2. 存储源表
-- ============================================================================
CREATE TABLE storage_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    storage_type VARCHAR(50) NOT NULL,
    base_path TEXT NOT NULL,
    webdav_url TEXT,
    webdav_username TEXT,
    webdav_password TEXT,
    is_enabled BOOLEAN DEFAULT true,
    last_scan_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

CREATE INDEX idx_storage_sources_user_id ON storage_sources(user_id);
CREATE INDEX idx_storage_sources_type ON storage_sources(storage_type);
CREATE INDEX idx_storage_sources_enabled ON storage_sources(user_id, is_enabled) WHERE is_enabled = true;
CREATE INDEX idx_storage_sources_last_scan ON storage_sources(last_scan_at);

COMMENT ON TABLE storage_sources IS '存储源表';
COMMENT ON COLUMN storage_sources.id IS '存储源ID';
COMMENT ON COLUMN storage_sources.user_id IS '所属用户ID';
COMMENT ON COLUMN storage_sources.name IS '存储源名称';
COMMENT ON COLUMN storage_sources.storage_type IS '存储类型：local, webdav';
COMMENT ON COLUMN storage_sources.base_path IS '基础路径';
COMMENT ON COLUMN storage_sources.webdav_url IS 'WebDAV URL';
COMMENT ON COLUMN storage_sources.webdav_username IS 'WebDAV 用户名';
COMMENT ON COLUMN storage_sources.webdav_password IS 'WebDAV 密码';
COMMENT ON COLUMN storage_sources.is_enabled IS '是否启用';
COMMENT ON COLUMN storage_sources.last_scan_at IS '最后扫描时间';
COMMENT ON COLUMN storage_sources.created_at IS '创建时间';
COMMENT ON COLUMN storage_sources.updated_at IS '更新时间';

CREATE TRIGGER update_storage_sources_updated_at
    BEFORE UPDATE ON storage_sources
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 3. 扫描任务表
-- ============================================================================
CREATE TABLE scan_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    scan_path TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    scanned_count INTEGER DEFAULT 0,
    found_count INTEGER DEFAULT 0,
    error_message TEXT,
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_scan_tasks_user_id ON scan_tasks(user_id);
CREATE INDEX idx_scan_tasks_storage_source ON scan_tasks(storage_source_id);
CREATE INDEX idx_scan_tasks_status ON scan_tasks(status);
CREATE INDEX idx_scan_tasks_created_at ON scan_tasks(created_at DESC);
CREATE INDEX idx_scan_tasks_user_status ON scan_tasks(user_id, status);

COMMENT ON TABLE scan_tasks IS '扫描任务表';
COMMENT ON COLUMN scan_tasks.id IS '任务ID';
COMMENT ON COLUMN scan_tasks.user_id IS '用户ID';
COMMENT ON COLUMN scan_tasks.storage_source_id IS '存储源ID';
COMMENT ON COLUMN scan_tasks.scan_path IS '扫描路径';
COMMENT ON COLUMN scan_tasks.status IS '状态：pending, running, completed, failed';
COMMENT ON COLUMN scan_tasks.scanned_count IS '已扫描文件数';
COMMENT ON COLUMN scan_tasks.found_count IS '发现媒体数';
COMMENT ON COLUMN scan_tasks.error_message IS '错误信息';
COMMENT ON COLUMN scan_tasks.started_at IS '开始时间';
COMMENT ON COLUMN scan_tasks.completed_at IS '完成时间';
COMMENT ON COLUMN scan_tasks.created_at IS '创建时间';
COMMENT ON COLUMN scan_tasks.updated_at IS '更新时间';

CREATE TRIGGER update_scan_tasks_updated_at
    BEFORE UPDATE ON scan_tasks
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 4. 电影元数据表（全局共享）
-- ============================================================================
CREATE TABLE movies_metadata (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tmdb_id INTEGER UNIQUE,
    imdb_id TEXT UNIQUE,
    douban_id TEXT,
    title TEXT NOT NULL,
    original_title TEXT,
    year INTEGER,
    overview TEXT,
    tagline TEXT,
    runtime INTEGER,
    rating REAL,
    vote_count INTEGER,
    genres TEXT[],
    countries TEXT[],
    languages TEXT[],
    directors TEXT[],
    actors TEXT[],
    writers TEXT[],
    poster_path TEXT,
    backdrop_path TEXT,
    trailer_url TEXT,
    is_scraped BOOLEAN DEFAULT false,
    scraped_at TIMESTAMP WITH TIME ZONE,
    scrape_source TEXT,
    scrape_error TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(title, year)
);

CREATE INDEX idx_movies_metadata_tmdb_id ON movies_metadata(tmdb_id) WHERE tmdb_id IS NOT NULL;
CREATE INDEX idx_movies_metadata_imdb_id ON movies_metadata(imdb_id) WHERE imdb_id IS NOT NULL;
CREATE INDEX idx_movies_metadata_douban_id ON movies_metadata(douban_id) WHERE douban_id IS NOT NULL;
CREATE INDEX idx_movies_metadata_title_year ON movies_metadata(title, year);
CREATE INDEX idx_movies_metadata_year ON movies_metadata(year) WHERE year IS NOT NULL;
CREATE INDEX idx_movies_metadata_is_scraped ON movies_metadata(is_scraped) WHERE is_scraped = false;
CREATE INDEX idx_movies_metadata_rating ON movies_metadata(rating DESC NULLS LAST);

COMMENT ON TABLE movies_metadata IS '电影元数据表（全局共享，去重）';
COMMENT ON COLUMN movies_metadata.id IS '元数据ID';
COMMENT ON COLUMN movies_metadata.tmdb_id IS 'TMDB ID（唯一，用于去重）';
COMMENT ON COLUMN movies_metadata.imdb_id IS 'IMDB ID（唯一）';
COMMENT ON COLUMN movies_metadata.douban_id IS '豆瓣ID';
COMMENT ON COLUMN movies_metadata.title IS '标题（中文优先）';
COMMENT ON COLUMN movies_metadata.original_title IS '原始标题';
COMMENT ON COLUMN movies_metadata.year IS '上映年份';
COMMENT ON COLUMN movies_metadata.overview IS '简介';
COMMENT ON COLUMN movies_metadata.tagline IS '标语';
COMMENT ON COLUMN movies_metadata.runtime IS '时长（分钟）';
COMMENT ON COLUMN movies_metadata.rating IS '评分（0-10）';
COMMENT ON COLUMN movies_metadata.vote_count IS '投票数';
COMMENT ON COLUMN movies_metadata.genres IS '类型数组';
COMMENT ON COLUMN movies_metadata.countries IS '国家数组';
COMMENT ON COLUMN movies_metadata.languages IS '语言数组';
COMMENT ON COLUMN movies_metadata.directors IS '导演数组';
COMMENT ON COLUMN movies_metadata.actors IS '演员数组';
COMMENT ON COLUMN movies_metadata.writers IS '编剧数组';
COMMENT ON COLUMN movies_metadata.poster_path IS '海报URL';
COMMENT ON COLUMN movies_metadata.backdrop_path IS '背景图URL';
COMMENT ON COLUMN movies_metadata.trailer_url IS '预告片URL';
COMMENT ON COLUMN movies_metadata.is_scraped IS '是否已刮削';
COMMENT ON COLUMN movies_metadata.scraped_at IS '刮削时间';
COMMENT ON COLUMN movies_metadata.scrape_source IS '刮削来源：tmdb, douban';
COMMENT ON COLUMN movies_metadata.scrape_error IS '刮削错误信息';
COMMENT ON COLUMN movies_metadata.created_at IS '创建时间';
COMMENT ON COLUMN movies_metadata.updated_at IS '更新时间';

CREATE TRIGGER update_movies_metadata_updated_at
    BEFORE UPDATE ON movies_metadata
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 5. 用户电影文件表（用户私有）
-- ============================================================================
CREATE TABLE user_movie_files (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    movie_metadata_id UUID NOT NULL REFERENCES movies_metadata(id) ON DELETE CASCADE,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    file_size BIGINT NOT NULL DEFAULT 0,
    custom_title TEXT,
    is_favorite BOOLEAN DEFAULT false,
    watch_progress INTEGER DEFAULT 0,
    last_watched_at TIMESTAMP WITH TIME ZONE,
    nfo_path TEXT,
    nfo_content TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, storage_source_id, file_path)
);

CREATE INDEX idx_user_movie_files_user_id ON user_movie_files(user_id);
CREATE INDEX idx_user_movie_files_metadata_id ON user_movie_files(movie_metadata_id);
CREATE INDEX idx_user_movie_files_storage_source ON user_movie_files(storage_source_id);
CREATE INDEX idx_user_movie_files_is_favorite ON user_movie_files(user_id, is_favorite) WHERE is_favorite = true;
CREATE INDEX idx_user_movie_files_last_watched ON user_movie_files(user_id, last_watched_at DESC NULLS LAST);
CREATE INDEX idx_user_movie_files_created_at ON user_movie_files(user_id, created_at DESC);

COMMENT ON TABLE user_movie_files IS '用户电影文件表（用户私有，关联共享元数据）';
COMMENT ON COLUMN user_movie_files.id IS '文件ID';
COMMENT ON COLUMN user_movie_files.user_id IS '用户ID';
COMMENT ON COLUMN user_movie_files.movie_metadata_id IS '关联的电影元数据ID';
COMMENT ON COLUMN user_movie_files.storage_source_id IS '存储源ID';
COMMENT ON COLUMN user_movie_files.file_path IS '文件路径';
COMMENT ON COLUMN user_movie_files.file_name IS '文件名';
COMMENT ON COLUMN user_movie_files.file_size IS '文件大小（字节）';
COMMENT ON COLUMN user_movie_files.custom_title IS '用户自定义标题';
COMMENT ON COLUMN user_movie_files.is_favorite IS '是否收藏';
COMMENT ON COLUMN user_movie_files.watch_progress IS '观看进度（秒）';
COMMENT ON COLUMN user_movie_files.last_watched_at IS '最后观看时间';
COMMENT ON COLUMN user_movie_files.nfo_path IS 'NFO文件路径';
COMMENT ON COLUMN user_movie_files.nfo_content IS 'NFO文件内容';
COMMENT ON COLUMN user_movie_files.created_at IS '创建时间';
COMMENT ON COLUMN user_movie_files.updated_at IS '更新时间';

CREATE TRIGGER update_user_movie_files_updated_at
    BEFORE UPDATE ON user_movie_files
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 6. 电视剧元数据表（全局共享）
-- ============================================================================
CREATE TABLE tv_shows_metadata (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tmdb_id INTEGER UNIQUE,
    imdb_id TEXT UNIQUE,
    douban_id TEXT,
    title TEXT NOT NULL,
    original_title TEXT,
    year INTEGER,
    overview TEXT,
    status TEXT,
    rating REAL,
    vote_count INTEGER,
    total_seasons INTEGER,
    total_episodes INTEGER,
    genres TEXT[],
    countries TEXT[],
    languages TEXT[],
    creators TEXT[],
    actors TEXT[],
    poster_path TEXT,
    backdrop_path TEXT,
    is_scraped BOOLEAN DEFAULT false,
    scraped_at TIMESTAMP WITH TIME ZONE,
    scrape_source TEXT,
    scrape_error TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tv_shows_metadata_tmdb_id ON tv_shows_metadata(tmdb_id) WHERE tmdb_id IS NOT NULL;
CREATE INDEX idx_tv_shows_metadata_imdb_id ON tv_shows_metadata(imdb_id) WHERE imdb_id IS NOT NULL;
CREATE INDEX idx_tv_shows_metadata_douban_id ON tv_shows_metadata(douban_id) WHERE douban_id IS NOT NULL;
CREATE INDEX idx_tv_shows_metadata_title_year ON tv_shows_metadata(title, year);
CREATE INDEX idx_tv_shows_metadata_year ON tv_shows_metadata(year) WHERE year IS NOT NULL;
CREATE INDEX idx_tv_shows_metadata_is_scraped ON tv_shows_metadata(is_scraped) WHERE is_scraped = false;
CREATE INDEX idx_tv_shows_metadata_status ON tv_shows_metadata(status);
CREATE INDEX idx_tv_shows_metadata_rating ON tv_shows_metadata(rating DESC NULLS LAST);

COMMENT ON TABLE tv_shows_metadata IS '电视剧元数据表（全局共享）';
COMMENT ON COLUMN tv_shows_metadata.id IS '元数据ID';
COMMENT ON COLUMN tv_shows_metadata.tmdb_id IS 'TMDB ID（唯一）';
COMMENT ON COLUMN tv_shows_metadata.imdb_id IS 'IMDB ID（唯一）';
COMMENT ON COLUMN tv_shows_metadata.douban_id IS '豆瓣ID';
COMMENT ON COLUMN tv_shows_metadata.title IS '标题';
COMMENT ON COLUMN tv_shows_metadata.original_title IS '原始标题';
COMMENT ON COLUMN tv_shows_metadata.year IS '首播年份';
COMMENT ON COLUMN tv_shows_metadata.overview IS '简介';
COMMENT ON COLUMN tv_shows_metadata.status IS '状态：Continuing, Ended';
COMMENT ON COLUMN tv_shows_metadata.rating IS '评分';
COMMENT ON COLUMN tv_shows_metadata.vote_count IS '投票数';
COMMENT ON COLUMN tv_shows_metadata.total_seasons IS '总季数';
COMMENT ON COLUMN tv_shows_metadata.total_episodes IS '总集数';
COMMENT ON COLUMN tv_shows_metadata.genres IS '类型数组';
COMMENT ON COLUMN tv_shows_metadata.countries IS '国家数组';
COMMENT ON COLUMN tv_shows_metadata.languages IS '语言数组';
COMMENT ON COLUMN tv_shows_metadata.creators IS '创作者数组';
COMMENT ON COLUMN tv_shows_metadata.actors IS '演员数组';
COMMENT ON COLUMN tv_shows_metadata.poster_path IS '海报URL';
COMMENT ON COLUMN tv_shows_metadata.backdrop_path IS '背景图URL';
COMMENT ON COLUMN tv_shows_metadata.is_scraped IS '是否已刮削';
COMMENT ON COLUMN tv_shows_metadata.scraped_at IS '刮削时间';
COMMENT ON COLUMN tv_shows_metadata.scrape_source IS '刮削来源';
COMMENT ON COLUMN tv_shows_metadata.scrape_error IS '刮削错误';
COMMENT ON COLUMN tv_shows_metadata.created_at IS '创建时间';
COMMENT ON COLUMN tv_shows_metadata.updated_at IS '更新时间';

CREATE TRIGGER update_tv_shows_metadata_updated_at
    BEFORE UPDATE ON tv_shows_metadata
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 7. 用户电视剧文件表（用户私有）
-- ============================================================================
CREATE TABLE user_tv_show_files (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    tv_show_metadata_id UUID NOT NULL REFERENCES tv_shows_metadata(id) ON DELETE CASCADE,
    season_number INTEGER NOT NULL,
    episode_number INTEGER NOT NULL,
    episode_title TEXT,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    file_size BIGINT NOT NULL DEFAULT 0,
    is_favorite BOOLEAN DEFAULT false,
    watch_progress INTEGER DEFAULT 0,
    is_watched BOOLEAN DEFAULT false,
    last_watched_at TIMESTAMP WITH TIME ZONE,
    nfo_path TEXT,
    nfo_content TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, storage_source_id, file_path)
);

CREATE INDEX idx_user_tv_show_files_user_id ON user_tv_show_files(user_id);
CREATE INDEX idx_user_tv_show_files_metadata_id ON user_tv_show_files(tv_show_metadata_id);
CREATE INDEX idx_user_tv_show_files_storage_source ON user_tv_show_files(storage_source_id);
CREATE INDEX idx_user_tv_show_files_season_episode ON user_tv_show_files(tv_show_metadata_id, season_number, episode_number);
CREATE INDEX idx_user_tv_show_files_is_favorite ON user_tv_show_files(user_id, is_favorite) WHERE is_favorite = true;
CREATE INDEX idx_user_tv_show_files_is_watched ON user_tv_show_files(user_id, is_watched);
CREATE INDEX idx_user_tv_show_files_last_watched ON user_tv_show_files(user_id, last_watched_at DESC NULLS LAST);
CREATE INDEX idx_user_tv_show_files_user_show ON user_tv_show_files(user_id, tv_show_metadata_id);

COMMENT ON TABLE user_tv_show_files IS '用户电视剧文件表（用户私有）';
COMMENT ON COLUMN user_tv_show_files.id IS '文件ID';
COMMENT ON COLUMN user_tv_show_files.user_id IS '用户ID';
COMMENT ON COLUMN user_tv_show_files.tv_show_metadata_id IS '电视剧元数据ID';
COMMENT ON COLUMN user_tv_show_files.season_number IS '季号';
COMMENT ON COLUMN user_tv_show_files.episode_number IS '集号';
COMMENT ON COLUMN user_tv_show_files.episode_title IS '集标题';
COMMENT ON COLUMN user_tv_show_files.storage_source_id IS '存储源ID';
COMMENT ON COLUMN user_tv_show_files.file_path IS '文件路径';
COMMENT ON COLUMN user_tv_show_files.file_name IS '文件名';
COMMENT ON COLUMN user_tv_show_files.file_size IS '文件大小（字节）';
COMMENT ON COLUMN user_tv_show_files.is_favorite IS '是否收藏';
COMMENT ON COLUMN user_tv_show_files.watch_progress IS '观看进度（秒）';
COMMENT ON COLUMN user_tv_show_files.is_watched IS '是否已观看';
COMMENT ON COLUMN user_tv_show_files.last_watched_at IS '最后观看时间';
COMMENT ON COLUMN user_tv_show_files.nfo_path IS 'NFO文件路径';
COMMENT ON COLUMN user_tv_show_files.nfo_content IS 'NFO文件内容';
COMMENT ON COLUMN user_tv_show_files.created_at IS '创建时间';
COMMENT ON COLUMN user_tv_show_files.updated_at IS '更新时间';

CREATE TRIGGER update_user_tv_show_files_updated_at
    BEFORE UPDATE ON user_tv_show_files
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 8. 电影别名表（多语言支持）
-- ============================================================================
CREATE TABLE movie_aliases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_metadata_id UUID NOT NULL REFERENCES movies_metadata(id) ON DELETE CASCADE,
    alias TEXT NOT NULL,
    language TEXT,
    alias_type TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(movie_metadata_id, alias, language)
);

CREATE INDEX idx_movie_aliases_alias ON movie_aliases(alias);
CREATE INDEX idx_movie_aliases_metadata_id ON movie_aliases(movie_metadata_id);
CREATE INDEX idx_movie_aliases_language ON movie_aliases(language);
CREATE INDEX idx_movie_aliases_type ON movie_aliases(alias_type);
CREATE INDEX idx_movie_aliases_alias_lower ON movie_aliases(LOWER(alias));

COMMENT ON TABLE movie_aliases IS '电影别名表（支持多语言匹配）';
COMMENT ON COLUMN movie_aliases.id IS '别名ID';
COMMENT ON COLUMN movie_aliases.movie_metadata_id IS '电影元数据ID';
COMMENT ON COLUMN movie_aliases.alias IS '别名';
COMMENT ON COLUMN movie_aliases.language IS '语言代码：zh-CN, zh-TW, en, ja等';
COMMENT ON COLUMN movie_aliases.alias_type IS '别名类型：original, translated, alternative, search';
COMMENT ON COLUMN movie_aliases.created_at IS '创建时间';

-- ============================================================================
-- 9. 电视剧别名表
-- ============================================================================
CREATE TABLE tv_show_aliases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tv_show_metadata_id UUID NOT NULL REFERENCES tv_shows_metadata(id) ON DELETE CASCADE,
    alias TEXT NOT NULL,
    language TEXT,
    alias_type TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(tv_show_metadata_id, alias, language)
);

CREATE INDEX idx_tv_show_aliases_alias ON tv_show_aliases(alias);
CREATE INDEX idx_tv_show_aliases_metadata_id ON tv_show_aliases(tv_show_metadata_id);
CREATE INDEX idx_tv_show_aliases_language ON tv_show_aliases(language);
CREATE INDEX idx_tv_show_aliases_type ON tv_show_aliases(alias_type);
CREATE INDEX idx_tv_show_aliases_alias_lower ON tv_show_aliases(LOWER(alias));

COMMENT ON TABLE tv_show_aliases IS '电视剧别名表（支持多语言）';
COMMENT ON COLUMN tv_show_aliases.id IS '别名ID';
COMMENT ON COLUMN tv_show_aliases.tv_show_metadata_id IS '电视剧元数据ID';
COMMENT ON COLUMN tv_show_aliases.alias IS '别名';
COMMENT ON COLUMN tv_show_aliases.language IS '语言代码';
COMMENT ON COLUMN tv_show_aliases.alias_type IS '别名类型';
COMMENT ON COLUMN tv_show_aliases.created_at IS '创建时间';

-- ============================================================================
-- 10. 匹配失败记录表（AI 辅助）
-- ============================================================================
CREATE TABLE match_failures (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    parsed_title TEXT,
    parsed_year INTEGER,
    parsed_season INTEGER,
    parsed_episode INTEGER,
    search_attempts INTEGER DEFAULT 0,
    last_search_query TEXT,
    last_search_results JSONB,
    ai_analyzed BOOLEAN DEFAULT false,
    ai_suggestion JSONB,
    ai_confidence REAL,
    status TEXT DEFAULT 'pending',
    resolved_metadata_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_match_failures_user_id ON match_failures(user_id);
CREATE INDEX idx_match_failures_storage_source ON match_failures(storage_source_id);
CREATE INDEX idx_match_failures_status ON match_failures(status);
CREATE INDEX idx_match_failures_ai_analyzed ON match_failures(ai_analyzed) WHERE ai_analyzed = false;
CREATE INDEX idx_match_failures_user_status ON match_failures(user_id, status);
CREATE INDEX idx_match_failures_created_at ON match_failures(created_at DESC);

COMMENT ON TABLE match_failures IS '匹配失败记录表（用于AI辅助和人工审核）';
COMMENT ON COLUMN match_failures.id IS '记录ID';
COMMENT ON COLUMN match_failures.user_id IS '用户ID';
COMMENT ON COLUMN match_failures.file_path IS '文件路径';
COMMENT ON COLUMN match_failures.file_name IS '文件名';
COMMENT ON COLUMN match_failures.storage_source_id IS '存储源ID';
COMMENT ON COLUMN match_failures.parsed_title IS '解析的标题';
COMMENT ON COLUMN match_failures.parsed_year IS '解析的年份';
COMMENT ON COLUMN match_failures.parsed_season IS '解析的季号';
COMMENT ON COLUMN match_failures.parsed_episode IS '解析的集号';
COMMENT ON COLUMN match_failures.search_attempts IS '搜索尝试次数';
COMMENT ON COLUMN match_failures.last_search_query IS '最后搜索关键词';
COMMENT ON COLUMN match_failures.last_search_results IS '最后搜索结果（JSON）';
COMMENT ON COLUMN match_failures.ai_analyzed IS '是否已AI分析';
COMMENT ON COLUMN match_failures.ai_suggestion IS 'AI建议（JSON）';
COMMENT ON COLUMN match_failures.ai_confidence IS 'AI置信度（0-1）';
COMMENT ON COLUMN match_failures.status IS '状态：pending, ai_processing, manual_review, resolved, ignored';
COMMENT ON COLUMN match_failures.resolved_metadata_id IS '已解决关联的元数据ID';
COMMENT ON COLUMN match_failures.created_at IS '创建时间';
COMMENT ON COLUMN match_failures.updated_at IS '更新时间';
COMMENT ON COLUMN match_failures.resolved_at IS '解决时间';

CREATE TRIGGER update_match_failures_updated_at
    BEFORE UPDATE ON match_failures
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 11. 合集表
-- ============================================================================
CREATE TABLE collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tmdb_collection_id INTEGER UNIQUE,
    name TEXT NOT NULL,
    overview TEXT,
    poster_path TEXT,
    backdrop_path TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_collections_tmdb_id ON collections(tmdb_collection_id) WHERE tmdb_collection_id IS NOT NULL;
CREATE INDEX idx_collections_name ON collections(name);

COMMENT ON TABLE collections IS '合集表（如漫威电影宇宙、哈利波特系列）';
COMMENT ON COLUMN collections.id IS '合集ID';
COMMENT ON COLUMN collections.tmdb_collection_id IS 'TMDB合集ID';
COMMENT ON COLUMN collections.name IS '合集名称';
COMMENT ON COLUMN collections.overview IS '合集简介';
COMMENT ON COLUMN collections.poster_path IS '海报URL';
COMMENT ON COLUMN collections.backdrop_path IS '背景图URL';
COMMENT ON COLUMN collections.created_at IS '创建时间';
COMMENT ON COLUMN collections.updated_at IS '更新时间';

CREATE TRIGGER update_collections_updated_at
    BEFORE UPDATE ON collections
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 12. 合集-电影关联表
-- ============================================================================
CREATE TABLE collection_movies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    collection_id UUID NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
    movie_metadata_id UUID NOT NULL REFERENCES movies_metadata(id) ON DELETE CASCADE,
    sort_order INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(collection_id, movie_metadata_id)
);

CREATE INDEX idx_collection_movies_collection_id ON collection_movies(collection_id);
CREATE INDEX idx_collection_movies_movie_id ON collection_movies(movie_metadata_id);
CREATE INDEX idx_collection_movies_sort_order ON collection_movies(collection_id, sort_order);

COMMENT ON TABLE collection_movies IS '合集-电影关联表';
COMMENT ON COLUMN collection_movies.id IS '关联ID';
COMMENT ON COLUMN collection_movies.collection_id IS '合集ID';
COMMENT ON COLUMN collection_movies.movie_metadata_id IS '电影元数据ID';
COMMENT ON COLUMN collection_movies.sort_order IS '排序顺序';
COMMENT ON COLUMN collection_movies.created_at IS '创建时间';

-- ============================================================================
-- 13. 用户自定义分类表
-- ============================================================================
CREATE TABLE user_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon TEXT,
    color VARCHAR(20),
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

CREATE INDEX idx_user_categories_user_id ON user_categories(user_id);
CREATE INDEX idx_user_categories_sort_order ON user_categories(user_id, sort_order);

COMMENT ON TABLE user_categories IS '用户自定义分类表（如：我的最爱、待观看、已观看等）';
COMMENT ON COLUMN user_categories.id IS '分类ID';
COMMENT ON COLUMN user_categories.user_id IS '用户ID';
COMMENT ON COLUMN user_categories.name IS '分类名称';
COMMENT ON COLUMN user_categories.description IS '分类描述';
COMMENT ON COLUMN user_categories.icon IS '图标';
COMMENT ON COLUMN user_categories.color IS '颜色代码';
COMMENT ON COLUMN user_categories.sort_order IS '排序顺序';
COMMENT ON COLUMN user_categories.created_at IS '创建时间';
COMMENT ON COLUMN user_categories.updated_at IS '更新时间';

CREATE TRIGGER update_user_categories_updated_at
    BEFORE UPDATE ON user_categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 14. 分类-电影关联表
-- ============================================================================
CREATE TABLE category_movies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id UUID NOT NULL REFERENCES user_categories(id) ON DELETE CASCADE,
    user_movie_file_id UUID NOT NULL REFERENCES user_movie_files(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(category_id, user_movie_file_id)
);

CREATE INDEX idx_category_movies_category_id ON category_movies(category_id);
CREATE INDEX idx_category_movies_file_id ON category_movies(user_movie_file_id);

COMMENT ON TABLE category_movies IS '分类-电影关联表';
COMMENT ON COLUMN category_movies.id IS '关联ID';
COMMENT ON COLUMN category_movies.category_id IS '分类ID';
COMMENT ON COLUMN category_movies.user_movie_file_id IS '用户电影文件ID';
COMMENT ON COLUMN category_movies.created_at IS '创建时间';

-- ============================================================================
-- 15. 分类-电视剧关联表
-- ============================================================================
CREATE TABLE category_tv_shows (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id UUID NOT NULL REFERENCES user_categories(id) ON DELETE CASCADE,
    user_tv_show_file_id UUID NOT NULL REFERENCES user_tv_show_files(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(category_id, user_tv_show_file_id)
);

CREATE INDEX idx_category_tv_shows_category_id ON category_tv_shows(category_id);
CREATE INDEX idx_category_tv_shows_file_id ON category_tv_shows(user_tv_show_file_id);

COMMENT ON TABLE category_tv_shows IS '分类-电视剧关联表';
COMMENT ON COLUMN category_tv_shows.id IS '关联ID';
COMMENT ON COLUMN category_tv_shows.category_id IS '分类ID';
COMMENT ON COLUMN category_tv_shows.user_tv_show_file_id IS '用户电视剧文件ID';
COMMENT ON COLUMN category_tv_shows.created_at IS '创建时间';

-- ============================================================================
-- 16. 用户自定义合集表
-- ============================================================================
CREATE TABLE user_collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    poster_path TEXT,
    backdrop_path TEXT,
    is_public BOOLEAN DEFAULT false,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

CREATE INDEX idx_user_collections_user_id ON user_collections(user_id);
CREATE INDEX idx_user_collections_is_public ON user_collections(is_public) WHERE is_public = true;
CREATE INDEX idx_user_collections_sort_order ON user_collections(user_id, sort_order);

COMMENT ON TABLE user_collections IS '用户自定义合集表（如：我的漫威系列、我的科幻片等）';
COMMENT ON COLUMN user_collections.id IS '合集ID';
COMMENT ON COLUMN user_collections.user_id IS '用户ID';
COMMENT ON COLUMN user_collections.name IS '合集名称';
COMMENT ON COLUMN user_collections.description IS '合集描述';
COMMENT ON COLUMN user_collections.poster_path IS '海报URL';
COMMENT ON COLUMN user_collections.backdrop_path IS '背景图URL';
COMMENT ON COLUMN user_collections.is_public IS '是否公开（分享给其他用户）';
COMMENT ON COLUMN user_collections.sort_order IS '排序顺序';
COMMENT ON COLUMN user_collections.created_at IS '创建时间';
COMMENT ON COLUMN user_collections.updated_at IS '更新时间';

CREATE TRIGGER update_user_collections_updated_at
    BEFORE UPDATE ON user_collections
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 17. 用户合集-电影关联表
-- ============================================================================
CREATE TABLE user_collection_movies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_collection_id UUID NOT NULL REFERENCES user_collections(id) ON DELETE CASCADE,
    user_movie_file_id UUID NOT NULL REFERENCES user_movie_files(id) ON DELETE CASCADE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_collection_id, user_movie_file_id)
);

CREATE INDEX idx_user_collection_movies_collection_id ON user_collection_movies(user_collection_id);
CREATE INDEX idx_user_collection_movies_file_id ON user_collection_movies(user_movie_file_id);
CREATE INDEX idx_user_collection_movies_sort_order ON user_collection_movies(user_collection_id, sort_order);

COMMENT ON TABLE user_collection_movies IS '用户合集-电影关联表';
COMMENT ON COLUMN user_collection_movies.id IS '关联ID';
COMMENT ON COLUMN user_collection_movies.user_collection_id IS '用户合集ID';
COMMENT ON COLUMN user_collection_movies.user_movie_file_id IS '用户电影文件ID';
COMMENT ON COLUMN user_collection_movies.sort_order IS '排序顺序';
COMMENT ON COLUMN user_collection_movies.created_at IS '创建时间';

-- ============================================================================
-- 18. 用户合集-电视剧关联表
-- ============================================================================
CREATE TABLE user_collection_tv_shows (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_collection_id UUID NOT NULL REFERENCES user_collections(id) ON DELETE CASCADE,
    user_tv_show_file_id UUID NOT NULL REFERENCES user_tv_show_files(id) ON DELETE CASCADE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_collection_id, user_tv_show_file_id)
);

CREATE INDEX idx_user_collection_tv_shows_collection_id ON user_collection_tv_shows(user_collection_id);
CREATE INDEX idx_user_collection_tv_shows_file_id ON user_collection_tv_shows(user_tv_show_file_id);
CREATE INDEX idx_user_collection_tv_shows_sort_order ON user_collection_tv_shows(user_collection_id, sort_order);

COMMENT ON TABLE user_collection_tv_shows IS '用户合集-电视剧关联表';
COMMENT ON COLUMN user_collection_tv_shows.id IS '关联ID';
COMMENT ON COLUMN user_collection_tv_shows.user_collection_id IS '用户合集ID';
COMMENT ON COLUMN user_collection_tv_shows.user_tv_show_file_id IS '用户电视剧文件ID';
COMMENT ON COLUMN user_collection_tv_shows.sort_order IS '排序顺序';
COMMENT ON COLUMN user_collection_tv_shows.created_at IS '创建时间';

-- ============================================================================
-- 19. 播放历史表
-- ============================================================================
CREATE TABLE watch_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    movie_file_id UUID NOT NULL REFERENCES user_movie_files(id) ON DELETE CASCADE,
    
    -- 播放进度
    progress INTEGER NOT NULL DEFAULT 0,
    duration INTEGER NOT NULL DEFAULT 0,
    
    -- 时间戳
    last_watched_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- 唯一约束：每个用户的每部电影只有一条历史记录
    UNIQUE(user_id, movie_file_id)
);

CREATE INDEX idx_watch_history_user_id ON watch_history(user_id);
CREATE INDEX idx_watch_history_movie_file_id ON watch_history(movie_file_id);
CREATE INDEX idx_watch_history_last_watched ON watch_history(user_id, last_watched_at DESC);

COMMENT ON TABLE watch_history IS '播放历史表';
COMMENT ON COLUMN watch_history.id IS '历史记录ID';
COMMENT ON COLUMN watch_history.user_id IS '用户ID';
COMMENT ON COLUMN watch_history.movie_file_id IS '用户电影文件ID';
COMMENT ON COLUMN watch_history.progress IS '播放进度（秒）';
COMMENT ON COLUMN watch_history.duration IS '总时长（秒）';
COMMENT ON COLUMN watch_history.last_watched_at IS '最后观看时间';
COMMENT ON COLUMN watch_history.created_at IS '创建时间';
COMMENT ON COLUMN watch_history.updated_at IS '更新时间';

CREATE TRIGGER update_watch_history_updated_at
    BEFORE UPDATE ON watch_history
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 20. 扫描路径表（记录用户选择的扫描目录）
-- ============================================================================
CREATE TABLE scan_paths (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    storage_source_id UUID NOT NULL REFERENCES storage_sources(id) ON DELETE CASCADE,
    path TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    movie_count INTEGER DEFAULT 0,
    last_scan_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, storage_source_id, path)
);

CREATE INDEX idx_scan_paths_user_id ON scan_paths(user_id);
CREATE INDEX idx_scan_paths_storage_source ON scan_paths(storage_source_id);
CREATE INDEX idx_scan_paths_is_active ON scan_paths(user_id, is_active) WHERE is_active = true;

COMMENT ON TABLE scan_paths IS '扫描路径表（记录用户选择的扫描目录）';
COMMENT ON COLUMN scan_paths.id IS '扫描路径ID';
COMMENT ON COLUMN scan_paths.user_id IS '用户ID';
COMMENT ON COLUMN scan_paths.storage_source_id IS '存储源ID';
COMMENT ON COLUMN scan_paths.path IS '扫描的目录路径';
COMMENT ON COLUMN scan_paths.is_active IS '是否启用';
COMMENT ON COLUMN scan_paths.movie_count IS '该路径下的电影数量';
COMMENT ON COLUMN scan_paths.last_scan_at IS '最后扫描时间';
COMMENT ON COLUMN scan_paths.created_at IS '创建时间';

-- ============================================================================
-- 21. 通知表
-- ============================================================================
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL,
    title TEXT NOT NULL,
    message TEXT,
    data JSONB,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(user_id, is_read) WHERE is_read = false;
CREATE INDEX idx_notifications_created_at ON notifications(user_id, created_at DESC);

COMMENT ON TABLE notifications IS '通知表';
COMMENT ON COLUMN notifications.id IS '通知ID';
COMMENT ON COLUMN notifications.user_id IS '用户ID';
COMMENT ON COLUMN notifications.type IS '通知类型: scan_started, scan_completed, scraping_progress, scraping_completed, files_added, files_removed';
COMMENT ON COLUMN notifications.title IS '通知标题';
COMMENT ON COLUMN notifications.message IS '通知消息';
COMMENT ON COLUMN notifications.data IS '额外数据（如任务 ID、进度等）';
COMMENT ON COLUMN notifications.is_read IS '是否已读';
COMMENT ON COLUMN notifications.created_at IS '创建时间';
