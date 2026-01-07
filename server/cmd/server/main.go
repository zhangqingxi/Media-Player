package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"media-player/internal/config"
	"media-player/internal/database"
	"media-player/internal/router"

	"github.com/joho/godotenv"
)

func main() {
	// 加载环境变量
	if err := godotenv.Load(); err != nil {
		log.Println("未找到 .env 文件，使用系统环境变量")
	}

	// 加载配置
	cfg := config.Load()

	// 连接数据库
	db, err := database.Connect(cfg.DatabaseURL)
	if err != nil {
		log.Fatalf("❌ 数据库连接失败: %v", err)
	}
	defer db.Close()

	log.Println("✅ 数据库连接成功")

	// 运行数据库迁移
	if cfg.Env == "development" {
		if err := database.Migrate(db); err != nil {
			log.Printf("⚠️  数据库迁移失败: %v", err)
		} else {
			log.Println("✅ 数据库迁移完成")
		}
	}

	// 创建路由
	r := router.Setup(cfg, db)

	// 创建 HTTP 服务器
	srv := &http.Server{
		Addr:         fmt.Sprintf(":%d", cfg.Port),
		Handler:      r,
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	// 启动服务器
	go func() {
		log.Printf("🚀 服务器启动成功")
		log.Printf("📝 版本: 1.0.0")
		log.Printf("🌍 环境: %s", cfg.Env)
		log.Printf("🔗 地址: http://localhost:%d", cfg.Port)
		log.Printf("📚 API 文档: http://localhost:%d/swagger/index.html", cfg.Port)

		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("❌ 服务器启动失败: %v", err)
		}
	}()

	// 优雅关闭
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	log.Println("🛑 正在关闭服务器...")

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := srv.Shutdown(ctx); err != nil {
		log.Fatalf("❌ 服务器强制关闭: %v", err)
	}

	log.Println("✅ 服务器已关闭")
}
