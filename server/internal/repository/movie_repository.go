package repository

import (
	"context"
	"database/sql"
	"fmt"

	"media-player/internal/model"

	"github.com/google/uuid"
)

type MovieRepository struct {
	db *sql.DB
}

func NewMovieRepository(db *sql.DB) *MovieRepository {
	return &MovieRepository{db: db}
}

func (r *MovieRepository) FindUserMovies(ctx context.Context, userID uuid.UUID, page, limit int) ([]model.MovieWithFile, int, error) {
	offset := (page - 1) * limit

	query := `
		SELECT 
			m.id, m.title, m.original_title, m.year, m.overview, m.rating,
			m.poster_path, m.backdrop_path, m.runtime, m.genres,
			f.id, f.file_path, f.file_name, f.file_size, f.is_favorite,
			f.watch_progress, f.last_watched_at
		FROM user_movie_files f
		JOIN movies_metadata m ON f.movie_metadata_id = m.id
		WHERE f.user_id = $1
		ORDER BY f.created_at DESC
		LIMIT $2 OFFSET $3
	`

	rows, err := r.db.QueryContext(ctx, query, userID, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()

	var movies []model.MovieWithFile
	for rows.Next() {
		var movie model.MovieWithFile
		err := rows.Scan(
			&movie.MetadataID, &movie.Title, &movie.OriginalTitle, &movie.Year,
			&movie.Overview, &movie.Rating, &movie.PosterPath, &movie.BackdropPath,
			&movie.Runtime, &movie.Genres,
			&movie.FileID, &movie.FilePath, &movie.FileName, &movie.FileSize,
			&movie.IsFavorite, &movie.WatchProgress, &movie.LastWatchedAt,
		)
		if err != nil {
			return nil, 0, err
		}
		movies = append(movies, movie)
	}

	var total int
	countQuery := `SELECT COUNT(*) FROM user_movie_files WHERE user_id = $1`
	err = r.db.QueryRowContext(ctx, countQuery, userID).Scan(&total)
	if err != nil {
		return nil, 0, err
	}

	return movies, total, nil
}

func (r *MovieRepository) FindByID(ctx context.Context, userID, movieFileID uuid.UUID) (*model.MovieWithFile, error) {
	query := `
		SELECT 
			m.id, m.tmdb_id, m.imdb_id, m.title, m.original_title, m.year,
			m.overview, m.tagline, m.runtime, m.rating, m.vote_count,
			m.genres, m.countries, m.languages, m.directors, m.actors,
			m.poster_path, m.backdrop_path, m.trailer_url,
			f.id, f.file_path, f.file_name, f.file_size, f.is_favorite,
			f.watch_progress, f.last_watched_at
		FROM user_movie_files f
		JOIN movies_metadata m ON f.movie_metadata_id = m.id
		WHERE f.user_id = $1 AND f.id = $2
	`

	var movie model.MovieWithFile
	err := r.db.QueryRowContext(ctx, query, userID, movieFileID).Scan(
		&movie.MetadataID, &movie.TmdbID, &movie.ImdbID, &movie.Title,
		&movie.OriginalTitle, &movie.Year, &movie.Overview, &movie.Tagline,
		&movie.Runtime, &movie.Rating, &movie.VoteCount, &movie.Genres,
		&movie.Countries, &movie.Languages, &movie.Directors, &movie.Actors,
		&movie.PosterPath, &movie.BackdropPath, &movie.TrailerURL,
		&movie.FileID, &movie.FilePath, &movie.FileName, &movie.FileSize,
		&movie.IsFavorite, &movie.WatchProgress, &movie.LastWatchedAt,
	)

	if err == sql.ErrNoRows {
		return nil, fmt.Errorf("电影不存在")
	}
	return &movie, err
}

func (r *MovieRepository) UpdateWatchProgress(ctx context.Context, userID, movieFileID uuid.UUID, progress int) error {
	query := `
		UPDATE user_movie_files
		SET watch_progress = $1, last_watched_at = NOW()
		WHERE user_id = $2 AND id = $3
	`
	result, err := r.db.ExecContext(ctx, query, progress, userID, movieFileID)
	if err != nil {
		return err
	}

	rows, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if rows == 0 {
		return fmt.Errorf("电影不存在")
	}

	return nil
}

func (r *MovieRepository) ToggleFavorite(ctx context.Context, userID, movieFileID uuid.UUID) error {
	query := `
		UPDATE user_movie_files
		SET is_favorite = NOT is_favorite
		WHERE user_id = $1 AND id = $2
	`
	result, err := r.db.ExecContext(ctx, query, userID, movieFileID)
	if err != nil {
		return err
	}

	rows, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if rows == 0 {
		return fmt.Errorf("电影不存在")
	}

	return nil
}
