import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/feed_repository.dart';
import '../datasource/feed_local_datasource.dart';
import '../models/article_model.dart';

class HiveFeedRepository implements FeedRepository {
  final FeedLocalDataSource localDataSource;

  const HiveFeedRepository({required this.localDataSource});

  @override
  Future<List<ArticleEntity>> getArticles({
    int page = 1,
    int pageSize = 20,
  }) async {
    final articles = await localDataSource.getCachedArticles();
    return _toEntities(_page(articles, page, pageSize));
  }

  @override
  Future<List<ArticleEntity>> getArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  }) async {
    final articles = await localDataSource.getArticlesByCategory(category);
    return _toEntities(_page(articles, page, pageSize));
  }

  @override
  Future<ArticleEntity> getArticleDetail(String articleId) async {
    final article = await localDataSource.getArticleById(articleId);
    if (article == null) throw StateError('Article not found: $articleId');
    return article.toEntity();
  }

  @override
  Future<List<ArticleEntity>> getCachedArticles() => getArticles();

  @override
  Future<List<ArticleEntity>> searchArticles(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final articles = await localDataSource.getCachedArticles();
    final matches = articles.where((article) {
      final searchable = [
        article.title,
        article.subtitle,
        article.description,
        article.author,
        article.category,
        ...article.tags,
      ].join(' ').toLowerCase();
      return searchable.contains(normalized);
    }).toList();
    return _toEntities(_page(matches, 1, matches.length));
  }

  @override
  Future<void> cacheArticles(List<ArticleEntity> articles) => localDataSource
      .cacheArticles(articles.map(ArticleModel.fromEntity).toList());

  @override
  Future<void> toggleBookmark(String articleId, bool isBookmarked) =>
      localDataSource.toggleBookmark(articleId, isBookmarked);

  List<ArticleModel> _page(List<ArticleModel> source, int page, int pageSize) {
    source.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    final start = (page - 1) * pageSize;
    if (start >= source.length) return const [];
    final end = (start + pageSize).clamp(0, source.length);
    return source.sublist(start, end);
  }

  List<ArticleEntity> _toEntities(List<ArticleModel> models) =>
      models.map((article) => article.toEntity()).toList();
}
