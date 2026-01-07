import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_provider.dart';
import '../models/watch_history.dart';
import '../repositories/watch_history_repository.dart';

// Repository Provider
final watchHistoryRepositoryProvider = Provider<WatchHistoryRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WatchHistoryRepository(apiClient);
});

// 播放历史列表 Provider
final watchHistoryListProvider =
    StateNotifierProvider<WatchHistoryListNotifier, AsyncValue<WatchHistoryListState>>((ref) {
  final repository = ref.watch(watchHistoryRepositoryProvider);
  return WatchHistoryListNotifier(repository);
});

class WatchHistoryListState {
  final List<WatchHistory> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  WatchHistoryListState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  WatchHistoryListState copyWith({
    List<WatchHistory>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return WatchHistoryListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class WatchHistoryListNotifier extends StateNotifier<AsyncValue<WatchHistoryListState>> {
  final WatchHistoryRepository _repository;

  WatchHistoryListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    state = const AsyncValue.loading();
    try {
      final response = await _repository.getWatchHistory(page: 1, pageSize: 20);
      state = AsyncValue.data(WatchHistoryListState(
        items: response.items,
        currentPage: response.page,
        hasMore: response.hasMore,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadMore() async {
    final currentState = state.value;
    if (currentState == null || !currentState.hasMore || currentState.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final response = await _repository.getWatchHistory(page: nextPage, pageSize: 20);

      state = AsyncValue.data(WatchHistoryListState(
        items: [...currentState.items, ...response.items],
        currentPage: response.page,
        hasMore: response.hasMore,
        isLoadingMore: false,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refresh() async {
    await loadHistory();
  }

  Future<void> deleteItem(String id) async {
    try {
      await _repository.deleteHistory(id);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }
}
