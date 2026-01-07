package config

import (
	"os"
	"strconv"
)

type Config struct {
	// 应用配置
	AppName string
	Env     string
	Port    int

	// 数据库配置
	DatabaseURL string

	// Redis 配置
	RedisURL string

	// JWT 配置
	JWTSecret    string
	JWTExpiresIn int

	// 115 网盘配置
	Cloud115AppID      string
	Cloud115AppKey     string
	Cloud115RedirectURI string

	// 邮件配置
	SMTPHost     string
	SMTPPort     int
	SMTPUsername string
	SMTPPassword string
	SMTPFrom     string
}

func Load() *Config {
	return &Config{
		AppName:             getEnv("APP_NAME", "MediaPlayer"),
		Env:                 getEnv("APP_ENV", "development"),
		Port:                getEnvInt("APP_PORT", 8000),
		DatabaseURL:         getEnv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/media_player?sslmode=disable"),
		RedisURL:            getEnv("REDIS_URL", "redis://localhost:6379/0"),
		JWTSecret:           getEnv("JWT_SECRET", "your-secret-key"),
		JWTExpiresIn:        getEnvInt("JWT_EXPIRES_IN", 86400),
		Cloud115AppID:       getEnv("CLOUD115_APP_ID", ""),
		Cloud115AppKey:      getEnv("CLOUD115_APP_KEY", ""),
		Cloud115RedirectURI: getEnv("CLOUD115_REDIRECT_URI", ""),
		SMTPHost:            getEnv("SMTP_HOST", ""),
		SMTPPort:            getEnvInt("SMTP_PORT", 587),
		SMTPUsername:        getEnv("SMTP_USERNAME", ""),
		SMTPPassword:        getEnv("SMTP_PASSWORD", ""),
		SMTPFrom:            getEnv("SMTP_FROM", ""),
	}
}

func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

func getEnvInt(key string, defaultValue int) int {
	if value := os.Getenv(key); value != "" {
		if intValue, err := strconv.Atoi(value); err == nil {
			return intValue
		}
	}
	return defaultValue
}
