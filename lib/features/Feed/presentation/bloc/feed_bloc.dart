import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/feed_repository.dart';
import 'feed_event.dart';
import 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final FeedRepository feedRepository;
  int _currentPage = 1;
  List<ArticleEntity> _allArticles = [];

  FeedBloc({required this.feedRepository}) : super(const FeedInitial()) {
    on<FetchFeedEvent>(_onFetchFeed);
    on<FetchFeedByCategoryEvent>(_onFetchFeedByCategory);
    on<FetchPersonalizedFeedEvent>(_onFetchPersonalizedFeed);
    on<FetchOpinionArticlesEvent>(_onFetchOpinionArticles);
    on<RefreshFeedEvent>(_onRefreshFeed);
    on<ToggleBookmarkEvent>(_onToggleBookmark);
    on<LoadMoreArticlesEvent>(_onLoadMore);
    on<SearchArticlesEvent>(_onSearchArticles);
  }

  Future<void> _onFetchOpinionArticles(
    FetchOpinionArticlesEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      final articles = await feedRepository.getArticlesByCategory(
        category: 'رأي',
        pageSize: 1000,
      );
      final topic = event.topic;
      final filtered = topic == null || topic == 'الكل'
          ? articles
          : articles.where((article) => article.tags.contains(topic)).toList();

      if (filtered.isEmpty) {
        emit(const FeedEmpty());
        return;
      }

      _currentPage = 1;
      _allArticles = filtered;
      emit(FeedLoaded(articles: filtered));
    } catch (error) {
      emit(FeedError('تعذر تحميل مقالات الرأي: $error'));
    }
  }

  Future<void> _onFetchPersonalizedFeed(
    FetchPersonalizedFeedEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      _currentPage = 1;
      final articles = await feedRepository.getArticles(
        page: 1,
        pageSize: 1000,
      );
      final categories = event.categories.toSet();
      final personalized = categories.isEmpty
          ? articles
          : articles
                .where((article) => categories.contains(article.category))
                .toList();

      if (personalized.isEmpty) {
        emit(const FeedEmpty());
        return;
      }

      _allArticles = personalized;
      emit(FeedLoaded(articles: personalized, currentPage: _currentPage));
    } catch (e) {
      emit(FeedError('Failed to load personalized feed: ${e.toString()}'));
    }
  }

  Future<void> _onFetchFeed(
    FetchFeedEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      _currentPage = event.page;
      final articles = await feedRepository.getArticles(
        page: event.page,
        pageSize: event.pageSize,
      );

      if (articles.isEmpty) {
        emit(const FeedEmpty());
        return;
      }

      _allArticles = articles;
      emit(FeedLoaded(articles: articles, currentPage: _currentPage));
    } catch (e) {
      emit(FeedError('Failed to load feed: ${e.toString()}'));
    }
  }

  Future<void> _onFetchFeedByCategory(
    FetchFeedByCategoryEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      _currentPage = event.page;
      final articles = await feedRepository.getArticlesByCategory(
        category: event.category,
        page: event.page,
        pageSize: event.pageSize,
      );

      if (articles.isEmpty) {
        emit(const FeedEmpty());
        return;
      }

      _allArticles = articles;
      emit(FeedLoaded(articles: articles, currentPage: _currentPage));
    } catch (e) {
      emit(FeedError('Failed to load category feed: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshFeed(
    RefreshFeedEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      _currentPage = 1;
      final articles = await feedRepository.getArticles();

      if (articles.isEmpty) {
        emit(const FeedEmpty());
        return;
      }

      _allArticles = articles;
      emit(FeedLoaded(articles: articles, currentPage: _currentPage));
    } catch (e) {
      emit(FeedError('Failed to refresh feed: ${e.toString()}'));
    }
  }

  Future<void> _onLoadMore(
    LoadMoreArticlesEvent event,
    Emitter<FeedState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FeedLoaded || currentState.hasReachedMax) {
      return;
    }

    try {
      _currentPage++;
      final newArticles = await feedRepository.getArticles(
        page: _currentPage,
        pageSize: 20,
      );

      if (newArticles.isEmpty) {
        emit(currentState.copyWith(hasReachedMax: true));
        return;
      }

      _allArticles.addAll(newArticles);
      emit(
        FeedLoaded(
          articles: _allArticles,
          hasReachedMax: false,
          currentPage: _currentPage,
        ),
      );
    } catch (e) {
      emit(FeedError('Failed to load more: ${e.toString()}'));
    }
  }

  Future<void> _onToggleBookmark(
    ToggleBookmarkEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      await feedRepository.toggleBookmark(event.articleId, event.isBookmarked);

      // Update the article in the list
      final updatedArticles = _allArticles.map((article) {
        if (article.id == event.articleId) {
          return article.copyWith(isBookmarked: event.isBookmarked);
        }
        return article;
      }).toList();

      _allArticles = updatedArticles;
      emit(FeedLoaded(articles: updatedArticles, currentPage: _currentPage));
    } catch (e) {
      emit(FeedError('Failed to update bookmark: ${e.toString()}'));
    }
  }

  Future<void> _onSearchArticles(
    SearchArticlesEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      final filtered = await feedRepository.searchArticles(event.query);

      if (filtered.isEmpty) {
        emit(const FeedEmpty());
      } else {
        emit(FeedLoaded(articles: filtered, currentPage: _currentPage));
      }
    } catch (e) {
      emit(FeedError('Search failed: ${e.toString()}'));
    }
  }
}
