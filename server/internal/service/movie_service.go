package service

import (
	"context"

	"media-player/internal/model"
	"media-player/internal/repository"

	"github.com/google/uuid"
)

type MovieService struct {
	movieRepo *repository.MovieRepository
}

func NewMovieService(movieRepo *repository.MovieRepository) *MovieService {
	return &MovieService{movieRepo: movieRepo}
}

func (s *MovieService) GetUserMovies(ctx context.Context, userID uuid.UUID, page, limit int) (*model.MovieListResponse, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 || limit > 100 {
		limit = 20
	}

	movies, total, err := s.movieRepo.FindUserMovies(ctx, userID, page, limit)
	if err != nil {
		return nil, err
	}

	return &model.MovieListResponse{
		Data:  movies,
		Total: total,
		Page:  page,
		Limit: limit,
	}, nil
}

func (s *MovieService) GetMovieDetail(ctx context.Context, userID, movieFileID uuid.UUID) (*model.MovieWithFile, error) {
	return s.movieRepo.FindByID(ctx, userID, movieFileID)
}

func (s *MovieService) UpdateWatchProgress(ctx context.Context, userID, movieFileID uuid.UUID, progress int) error {
	return s.movieRepo.UpdateWatchProgress(ctx, userID, movieFileID, progress)
}

func (s *MovieService) ToggleFavorite(ctx context.Context, userID, movieFileID uuid.UUID) error {
	return s.movieRepo.ToggleFavorite(ctx, userID, movieFileID)
}
