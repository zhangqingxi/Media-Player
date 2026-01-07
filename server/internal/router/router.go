package router

import (
	"database/sql"
	"fmt"

	"media-player/internal/config"
	"media-player/internal/handler"
	"media-player/internal/middleware"
	"media-player/internal/repository"
	"media-player/internal/service"

	"github.com/gin-gonic/gin"
)

func Setup(cfg *config.Config, db *sql.DB) *gin.Engine {
	if cfg.Env == "production" {
		gin.SetMode(gin.ReleaseMode)
	}

	r := gin.Default()

	r.Use(middleware.CORSMiddleware())

	// 初始化 Repository
	userRepo := repository.NewUserRepository(db)
	movieRepo := repository.NewMovieRepository(db)
	historyRepo := repository.NewWatchHistoryRepository(db)

	// 初始化 Service
	emailService := service.NewEmailService(
		cfg.SMTPHost, cfg.SMTPPort,
		cfg.SMTPUsername, cfg.SMTPPassword, cfg.SMTPFrom,
		cfg.AppName,
	)
	fmt.Printf("📧 邮件配置: Host='%s', Port=%d, Username='%s'\n", cfg.SMTPHost, cfg.SMTPPort, cfg.SMTPUsername)
	authService := service.NewAuthService(userRepo, emailService, cfg.JWTSecret, cfg.JWTExpiresIn)
	movieService := service.NewMovieService(movieRepo)
	historyService := service.NewWatchHistoryService(historyRepo)

	// 初始化 Handler
	authHandler := handler.NewAuthHandler(authService)
	movieHandler := handler.NewMovieHandler(movieService)
	historyHandler := handler.NewWatchHistoryHandler(historyService)

	// 健康检查
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"status":  "ok",
			"version": "1.0.0",
		})
	})

	// API v1
	v1 := r.Group("/api/v1")
	{
		// 认证路由（无需认证）
		auth := v1.Group("/auth")
		{
			auth.POST("/send-code", authHandler.SendVerificationCode)
			auth.POST("/register", authHandler.Register)
			auth.POST("/login", authHandler.Login)
			auth.POST("/reset-password", authHandler.ResetPassword)
		}

		// 需要认证的路由
		authenticated := v1.Group("")
		authenticated.Use(middleware.AuthMiddleware(authService))
		{
			// 电影
			movies := authenticated.Group("/movies")
			{
				movies.GET("", movieHandler.GetMovies)
				movies.GET("/:id", movieHandler.GetMovieDetail)
				movies.POST("/:id/favorite", movieHandler.ToggleFavorite)
			}

			// 观看历史
			history := authenticated.Group("/watch-history")
			{
				history.GET("", historyHandler.GetHistory)
				history.POST("", historyHandler.UpdateProgress)
			}
		}
	}

	return r
}
