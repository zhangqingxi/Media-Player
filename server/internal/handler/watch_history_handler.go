package handler

import (
	"net/http"
	"strconv"

	"media-player/internal/model"
	"media-player/internal/service"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type WatchHistoryHandler struct {
	historyService *service.WatchHistoryService
}

func NewWatchHistoryHandler(historyService *service.WatchHistoryService) *WatchHistoryHandler {
	return &WatchHistoryHandler{historyService: historyService}
}

func (h *WatchHistoryHandler) UpdateProgress(c *gin.Context) {
	userID := c.MustGet("user_id").(uuid.UUID)

	var req model.UpdateWatchProgressRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if err := h.historyService.UpdateProgress(c.Request.Context(), userID, &req); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "进度已更新"})
}

func (h *WatchHistoryHandler) GetHistory(c *gin.Context) {
	userID := c.MustGet("user_id").(uuid.UUID)

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))

	histories, total, err := h.historyService.GetHistory(c.Request.Context(), userID, page, limit)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"data":  histories,
		"total": total,
		"page":  page,
		"limit": limit,
	})
}
