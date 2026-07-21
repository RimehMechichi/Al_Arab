import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/feed_repository.dart';
import '../datasource/feed_local_datasource.dart';
import '../datasource/feed_remote_datasource.dart';
import '../models/article_model.dart';

class FeedRepositoryImpl implements FeedRepository {
  final FeedRemoteDataSource remoteDataSource;
  final FeedLocalDataSource localDataSource;

  FeedRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<ArticleEntity>> getArticles({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      // Try to fetch from remote first
      final remoteArticles = await remoteDataSource.fetchArticles(
        page: page,
        pageSize: pageSize,
      );

      // Cache the articles
      await localDataSource.cacheArticles(remoteArticles);

      // Convert models to entities
      return remoteArticles.map((model) => model.toEntity()).toList();
    } catch (e) {
      // If remote fails, try to get from cache
      final cachedArticles = await localDataSource.getCachedArticles();
      return cachedArticles.map((model) => model.toEntity()).toList();
    }
  }

  @override
  Future<List<ArticleEntity>> getArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final remoteArticles = await remoteDataSource.fetchArticlesByCategory(
        category: category,
        page: page,
        pageSize: pageSize,
      );

      return remoteArticles.map((model) => model.toEntity()).toList();
    } catch (e) {
      // Fallback to cached articles filtered by category
      final cachedArticles = await localDataSource.getArticlesByCategory(
        category,
      );
      return cachedArticles.map((model) => model.toEntity()).toList();
    }
  }

  @override
  Future<ArticleEntity> getArticleDetail(String articleId) async {
    try {
      final remoteArticle = await remoteDataSource.fetchArticleDetail(
        articleId,
      );
      await localDataSource.saveArticle(remoteArticle);
      return remoteArticle.toEntity();
    } catch (e) {
      final cachedArticle = await localDataSource.getArticleById(articleId);
      if (cachedArticle != null) {
        return cachedArticle.toEntity();
      }
      rethrow;
    }
  }

  @override
  Future<List<ArticleEntity>> getCachedArticles() async {
    final cachedArticles = await localDataSource.getCachedArticles();
    return cachedArticles.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<ArticleEntity>> searchArticles(String query) async {
    final normalized = query.trim().toLowerCase();
    final cachedArticles = await localDataSource.getCachedArticles();
    return cachedArticles
        .where((article) {
          final searchable = [
            article.title,
            article.subtitle,
            article.description,
            article.author,
            article.category,
            ...article.tags,
          ].join(' ').toLowerCase();
          return searchable.contains(normalized);
        })
        .map((article) => article.toEntity())
        .toList();
  }

  @override
  Future<void> cacheArticles(List<ArticleEntity> articles) async {
    final models = articles
        .map((entity) => ArticleModel.fromEntity(entity))
        .toList();
    await localDataSource.cacheArticles(models);
  }

  @override
  Future<void> toggleBookmark(String articleId, bool isBookmarked) async {
    await localDataSource.toggleBookmark(articleId, isBookmarked);
  }
}
