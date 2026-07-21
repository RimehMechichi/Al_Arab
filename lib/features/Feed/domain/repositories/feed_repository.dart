import '../entities/article_entity.dart';

abstract class FeedRepository {
  Future<List<ArticleEntity>> getArticles({int page = 1, int pageSize = 20});
  Future<List<ArticleEntity>> getArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  });
  Future<ArticleEntity> getArticleDetail(String articleId);
  Future<List<ArticleEntity>> getCachedArticles();
  Future<List<ArticleEntity>> searchArticles(String query);
  Future<void> cacheArticles(List<ArticleEntity> articles);
  Future<void> toggleBookmark(String articleId, bool isBookmarked);
}
