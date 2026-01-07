package repository

import (
	"context"
	"database/sql"

	"media-player/internal/model"

	"github.com/google/uuid"
)

type WatchHistoryRepository struct {
	db *sql.DB
}

func NewWatchHistoryRepository(db *sql.DB) *WatchHistoryRepository {
	return &WatchHistoryRepository{db: db}
}

func (r *WatchHistoryRepository) Upsert(ctx context.Context, history *model.WatchHistory) error {
	query := `
		INSERT INTO watch_history (id, user_id, movie_file_id, progress, duration, last_watched_at)
		VALUES ($1, $2, $3, $4, $5, NOW())
		ON CONFLICT (user_id, movie_file_id)
		DO UPDATE SET
			progress = EXCLUDED.progress,
			duration = EXCLUDED.duration,
			last_watched_at = NOW(),
			updated_at = NOW()
		RETURNING id, created_at, updated_at, last_watched_at
	`
	return r.db.QueryRowContext(ctx, query,
		history.ID, history.UserID, history.MovieFileID,
		history.Progress, history.Duration,
	).Scan(&history.ID, &history.CreatedAt, &history.UpdatedAt, &history.LastWatchedAt)
}

func (r *WatchHistoryRepository) FindByUser(ctx context.Context, userID uuid.UUID, page, limit int) ([]model.WatchHistoryWithMovie, int, error) {
	offset := (page - 1) * limit

	query := `
		SELECT 
			h.id, h.progress, h.duration, h.last_watched_at,
			m.id, m.title, m.year, m.rating, m.poster_path, m.runtime,
			f.id, f.file_path, f.file_name
		FROM watch_history h
		JOIN user_movie_files f ON h.movie_file_id = f.id
		JOIN movies_metadata m ON f.movie_metadata_id = m.id
		WHERE h.user_id = $1
		ORDER BY h.last_watched_at DESC
		LIMIT $2 OFFSET $3
	`

	rows, err := r.db.QueryContext(ctx, query, userID, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()

	var histories []model.WatchHistoryWithMovie
	for rows.Next() {
		var h model.WatchHistoryWithMovie
		err := rows.Scan(
			&h.ID, &h.Progress, &h.Duration, &h.LastWatchedAt,
			&h.Movie.MetadataID, &h.Movie.Title, &h.Movie.Year, &h.Movie.Rating,
			&h.Movie.PosterPath, &h.Movie.Runtime,
			&h.Movie.FileID, &h.Movie.FilePath, &h.Movie.FileName,
		)
		if err != nil {
			return nil, 0, err
		}
		histories = append(histories, h)
	}

	var total int
	countQuery := `SELECT COUNT(*) FROM watch_history WHERE user_id = $1`
	err = r.db.QueryRowContext(ctx, countQuery, userID).Scan(&total)
	if err != nil {
		return nil, 0, err
	}

	return histories, total, nil
}
