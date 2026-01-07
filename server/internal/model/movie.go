package model

import (
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
)

// MovieMetadata 电影元数据（全局共享）
type MovieMetadata struct {
	ID            uuid.UUID      `json:"id" db:"id"`
	TmdbID        *int           `json:"tmdb_id,omitempty" db:"tmdb_id"`
	ImdbID        *string        `json:"imdb_id,omitempty" db:"imdb_id"`
	DoubanID      *string        `json:"douban_id,omitempty" db:"douban_id"`
	Title         string         `json:"title" db:"title"`
	OriginalTitle *string        `json:"original_title,omitempty" db:"original_title"`
	Year          *int           `json:"year,omitempty" db:"year"`
	Overview      *string        `json:"overview,omitempty" db:"overview"`
	Tagline       *string        `json:"tagline,omitempty" db:"tagline"`
	Runtime       *int           `json:"runtime,omitempty" db:"runtime"`
	Rating        *float32       `json:"rating,omitempty" db:"rating"`
	VoteCount     *int           `json:"vote_count,omitempty" db:"vote_count"`
	Genres        pgtype.Array[string] `json:"genres,omitempty" db:"genres"`
	Countries     pgtype.Array[string] `json:"countries,omitempty" db:"countries"`
	Languages     pgtype.Array[string] `json:"languages,omitempty" db:"languages"`
	Directors     pgtype.Array[string] `json:"directors,omitempty" db:"directors"`
	Actors        pgtype.Array[string] `json:"actors,omitempty" db:"actors"`
	Writers       pgtype.Array[string] `json:"writers,omitempty" db:"writers"`
	PosterPath    *string        `json:"poster_path,omitempty" db:"poster_path"`
	BackdropPath  *string        `json:"backdrop_path,omitempty" db:"backdrop_path"`
	TrailerURL    *string        `json:"trailer_url,omitempty" db:"trailer_url"`
	IsScraped     bool           `json:"is_scraped" db:"is_scraped"`
	ScrapedAt     *time.Time     `json:"scraped_at,omitempty" db:"scraped_at"`
	ScrapeSource  *string        `json:"scrape_source,omitempty" db:"scrape_source"`
	ScrapeError   *string        `json:"scrape_error,omitempty" db:"scrape_error"`
	CreatedAt     time.Time      `json:"created_at" db:"created_at"`
	UpdatedAt     time.Time      `json:"updated_at" db:"updated_at"`
}

// UserMovieFile 用户电影文件（用户私有）
type UserMovieFile struct {
	ID              uuid.UUID  `json:"id" db:"id"`
	UserID          uuid.UUID  `json:"user_id" db:"user_id"`
	MovieMetadataID uuid.UUID  `json:"movie_metadata_id" db:"movie_metadata_id"`
	StorageSourceID uuid.UUID  `json:"storage_source_id" db:"storage_source_id"`
	FilePath        string     `json:"file_path" db:"file_path"`
	FileName        string     `json:"file_name" db:"file_name"`
	FileSize        int64      `json:"file_size" db:"file_size"`
	CustomTitle     *string    `json:"custom_title,omitempty" db:"custom_title"`
	IsFavorite      bool       `json:"is_favorite" db:"is_favorite"`
	WatchProgress   int        `json:"watch_progress" db:"watch_progress"`
	LastWatchedAt   *time.Time `json:"last_watched_at,omitempty" db:"last_watched_at"`
	CreatedAt       time.Time  `json:"created_at" db:"created_at"`
	UpdatedAt       time.Time  `json:"updated_at" db:"updated_at"`
}

// MovieWithFile 电影元数据 + 用户文件
type MovieWithFile struct {
	// 元数据
	MetadataID    uuid.UUID      `json:"metadata_id" db:"metadata_id"`
	TmdbID        *int           `json:"tmdb_id,omitempty" db:"tmdb_id"`
	ImdbID        *string        `json:"imdb_id,omitempty" db:"imdb_id"`
	Title         string         `json:"title" db:"title"`
	OriginalTitle *string        `json:"original_title,omitempty" db:"original_title"`
	Year          *int           `json:"year,omitempty" db:"year"`
	Overview      *string        `json:"overview,omitempty" db:"overview"`
	Tagline       *string        `json:"tagline,omitempty" db:"tagline"`
	Runtime       *int           `json:"runtime,omitempty" db:"runtime"`
	Rating        *float32       `json:"rating,omitempty" db:"rating"`
	VoteCount     *int           `json:"vote_count,omitempty" db:"vote_count"`
	Genres        pgtype.Array[string] `json:"genres,omitempty" db:"genres"`
	Countries     pgtype.Array[string] `json:"countries,omitempty" db:"countries"`
	Languages     pgtype.Array[string] `json:"languages,omitempty" db:"languages"`
	Directors     pgtype.Array[string] `json:"directors,omitempty" db:"directors"`
	Actors        pgtype.Array[string] `json:"actors,omitempty" db:"actors"`
	Writers       pgtype.Array[string] `json:"writers,omitempty" db:"writers"`
	PosterPath    *string        `json:"poster_path,omitempty" db:"poster_path"`
	BackdropPath  *string        `json:"backdrop_path,omitempty" db:"backdrop_path"`
	TrailerURL    *string        `json:"trailer_url,omitempty" db:"trailer_url"`
	
	// 用户文件
	FileID        uuid.UUID  `json:"file_id" db:"file_id"`
	FilePath      string     `json:"file_path" db:"file_path"`
	FileName      string     `json:"file_name" db:"file_name"`
	FileSize      int64      `json:"file_size" db:"file_size"`
	CustomTitle   *string    `json:"custom_title,omitempty" db:"custom_title"`
	IsFavorite    bool       `json:"is_favorite" db:"is_favorite"`
	WatchProgress int        `json:"watch_progress" db:"watch_progress"`
	LastWatchedAt *time.Time `json:"last_watched_at,omitempty" db:"last_watched_at"`
}

// MovieListResponse 电影列表响应
type MovieListResponse struct {
	Data  []MovieWithFile `json:"data"`
	Total int             `json:"total"`
	Page  int             `json:"page"`
	Limit int             `json:"limit"`
}
