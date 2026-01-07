package service

import (
	"context"

	"media-player/internal/model"
	"media-player/internal/repository"

	"github.com/google/uuid"
)

type WatchHistoryService struct {
	historyRepo *repository.WatchHistoryRepository
}

func NewWatchHistoryService(historyRepo *repository.WatchHistoryRepository) *WatchHistoryService {
	return &WatchHistoryService{historyRepo: historyRepo}
}

func (s *WatchHistoryService) UpdateProgress(ctx context.Context, userID uuid.UUID, req *model.UpdateWatchProgressRequest) error {
	history := &model.WatchHistory{
		ID:          uuid.New(),
		UserID:      userID,
		MovieFileID: req.MovieFileID,
		Progress:    req.Progress,
		Duration:    req.Duration,
	}

	return s.historyRepo.Upsert(ctx, history)
}

func (s *WatchHistoryService) GetHistory(ctx context.Context, userID uuid.UUID, page, limit int) ([]model.WatchHistoryWithMovie, int, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 || limit > 100 {
		limit = 20
	}

	return s.historyRepo.FindByUser(ctx, userID, page, limit)
}
