package model

import (
	"time"

	"github.com/google/uuid"
)

// WatchHistory 播放历史
type WatchHistory struct {
	ID            uuid.UUID `json:"id" db:"id"`
	UserID        uuid.UUID `json:"user_id" db:"user_id"`
	MovieFileID   uuid.UUID `json:"movie_file_id" db:"movie_file_id"`
	Progress      int       `json:"progress" db:"progress"`
	Duration      int       `json:"duration" db:"duration"`
	LastWatchedAt time.Time `json:"last_watched_at" db:"last_watched_at"`
	CreatedAt     time.Time `json:"created_at" db:"created_at"`
	UpdatedAt     time.Time `json:"updated_at" db:"updated_at"`
}

// WatchHistoryWithMovie 播放历史 + 电影信息
type WatchHistoryWithMovie struct {
	WatchHistory
	Movie MovieWithFile `json:"movie"`
}

// UpdateWatchProgressRequest 更新播放进度请求
type UpdateWatchProgressRequest struct {
	MovieFileID uuid.UUID `json:"movie_file_id" binding:"required"`
	Progress    int       `json:"progress" binding:"required,min=0"`
	Duration    int       `json:"duration" binding:"required,min=1"`
}
