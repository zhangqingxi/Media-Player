import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_provider.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

// Repository Provider
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MovieRepository(apiClient);
});

// 最近电影 Provider
final recentMoviesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getRecentMovies(limit: 10);
});

// 电影列表 Provider
final movieListProvider = StateNotifierProvider<MovieListNotifier, AsyncValue<MovieListState>>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return MovieListNotifier(repository);
});

class MovieListState {
  final List<Movie> movies;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  MovieListState({
    required this.movies,
    required this.currentPage,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  MovieListState copyWith({
    List<Movie>? movies,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return MovieListState(
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class MovieListNotifier extends StateNotifier<AsyncValue<MovieListState>> {
  final MovieRepository _repository;

  MovieListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadMovies();
  }

  Future<void> loadMovies() async {
    state = const AsyncValue.loading();
    try {
      final response = await _repository.getMovies(page: 1, pageSize: 20);
      state = AsyncValue.data(MovieListState(
        movies: response.movies,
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
      final response = await _repository.getMovies(page: nextPage, pageSize: 20);
      
      state = AsyncValue.data(MovieListState(
        movies: [...currentState.movies, ...response.movies],
        currentPage: response.page,
        hasMore: response.hasMore,
        isLoadingMore: false,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refresh() async {
    await loadMovies();
  }
}

// 电影详情 Provider
final movieDetailProvider = FutureProvider.family<Movie, String>((ref, id) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getMovieById(id);
});

// 搜索 Provider
final movieSearchProvider = StateNotifierProvider<MovieSearchNotifier, AsyncValue<List<Movie>>>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return MovieSearchNotifier(repository);
});

class MovieSearchNotifier extends StateNotifier<AsyncValue<List<Movie>>> {
  final MovieRepository _repository;

  MovieSearchNotifier(this._repository) : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    if (query.isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final results = await _repository.searchMovies(query);
      state = AsyncValue.data(results);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void clear() {
    state = const AsyncValue.data([]);
  }
}
