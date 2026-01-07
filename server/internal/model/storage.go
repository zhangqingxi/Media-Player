package model

import (
	"time"

	"github.com/google/uuid"
)

// StorageSource 存储源
type StorageSource struct {
	ID              uuid.UUID  `json:"id" db:"id"`
	UserID          uuid.UUID  `json:"user_id" db:"user_id"`
	Name            string     `json:"name" db:"name"`
	StorageType     string     `json:"storage_type" db:"storage_type"`
	BasePath        string     `json:"base_path" db:"base_path"`
	WebdavURL       *string    `json:"webdav_url,omitempty" db:"webdav_url"`
	WebdavUsername  *string    `json:"webdav_username,omitempty" db:"webdav_username"`
	WebdavPassword  *string    `json:"-" db:"webdav_password"`
	IsEnabled       bool       `json:"is_enabled" db:"is_enabled"`
	LastScanAt      *time.Time `json:"last_scan_at,omitempty" db:"last_scan_at"`
	CreatedAt       time.Time  `json:"created_at" db:"created_at"`
	UpdatedAt       time.Time  `json:"updated_at" db:"updated_at"`
}

// CreateStorageSourceRequest 创建存储源请求
type CreateStorageSourceRequest struct {
	Name           string  `json:"name" binding:"required"`
	StorageType    string  `json:"storage_type" binding:"required,oneof=local webdav cloud115"`
	BasePath       string  `json:"base_path" binding:"required"`
	WebdavURL      *string `json:"webdav_url,omitempty"`
	WebdavUsername *string `json:"webdav_username,omitempty"`
	WebdavPassword *string `json:"webdav_password,omitempty"`
}

// UpdateStorageSourceRequest 更新存储源请求
type UpdateStorageSourceRequest struct {
	Name           *string `json:"name,omitempty"`
	BasePath       *string `json:"base_path,omitempty"`
	WebdavURL      *string `json:"webdav_url,omitempty"`
	WebdavUsername *string `json:"webdav_username,omitempty"`
	WebdavPassword *string `json:"webdav_password,omitempty"`
	IsEnabled      *bool   `json:"is_enabled,omitempty"`
}
