package database

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"time"

	_ "github.com/jackc/pgx/v5/stdlib"
)

func Connect(databaseURL string) (*sql.DB, error) {
	db, err := sql.Open("pgx", databaseURL)
	if err != nil {
		return nil, fmt.Errorf("打开数据库连接失败: %w", err)
	}

	// 配置连接池
	db.SetMaxOpenConns(25)
	db.SetMaxIdleConns(5)
	db.SetConnMaxLifetime(5 * time.Minute)

	// 测试连接
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := db.PingContext(ctx); err != nil {
		return nil, fmt.Errorf("数据库 ping 失败: %w", err)
	}

	return db, nil
}

func Migrate(db *sql.DB) error {
	// 检查迁移表是否存在
	_, err := db.Exec(`
		CREATE TABLE IF NOT EXISTS schema_migrations (
			version VARCHAR(255) PRIMARY KEY,
			applied_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
		)
	`)
	if err != nil {
		return fmt.Errorf("创建迁移表失败: %w", err)
	}

	// 检查是否已应用初始迁移
	var exists bool
	err = db.QueryRow("SELECT EXISTS(SELECT 1 FROM schema_migrations WHERE version = '20250105000001')").Scan(&exists)
	if err != nil {
		return fmt.Errorf("检查迁移状态失败: %w", err)
	}

	if exists {
		return nil
	}

	// 读取并执行迁移文件
	migrationSQL, err := os.ReadFile("migrations/20250105000001_init_schema.up.sql")
	if err != nil {
		return fmt.Errorf("读取迁移文件失败: %w", err)
	}

	// 执行迁移
	_, err = db.Exec(string(migrationSQL))
	if err != nil {
		return fmt.Errorf("执行迁移失败: %w", err)
	}

	// 记录迁移
	_, err = db.Exec("INSERT INTO schema_migrations (version) VALUES ('20250105000001')")
	if err != nil {
		return fmt.Errorf("记录迁移失败: %w", err)
	}

	return nil
}
