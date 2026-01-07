-- ============================================================================
-- 回滚数据库初始化
-- ============================================================================

-- 删除所有表（按依赖关系倒序）
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS scan_paths CASCADE;
DROP TABLE IF EXISTS user_collection_tv_shows CASCADE;
DROP TABLE IF EXISTS user_collection_movies CASCADE;
DROP TABLE IF EXISTS user_collections CASCADE;
DROP TABLE IF EXISTS category_tv_shows CASCADE;
DROP TABLE IF EXISTS category_movies CASCADE;
DROP TABLE IF EXISTS user_categories CASCADE;
DROP TABLE IF EXISTS collection_movies CASCADE;
DROP TABLE IF EXISTS collections CASCADE;
DROP TABLE IF EXISTS match_failures CASCADE;
DROP TABLE IF EXISTS tv_show_aliases CASCADE;
DROP TABLE IF EXISTS movie_aliases CASCADE;
DROP TABLE IF EXISTS user_tv_show_files CASCADE;
DROP TABLE IF EXISTS tv_shows_metadata CASCADE;
DROP TABLE IF EXISTS watch_history CASCADE;
DROP TABLE IF EXISTS user_movie_files CASCADE;
DROP TABLE IF EXISTS movies_metadata CASCADE;
DROP TABLE IF EXISTS scan_tasks CASCADE;
DROP TABLE IF EXISTS storage_sources CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 删除函数
DROP FUNCTION IF EXISTS update_updated_at_column();
