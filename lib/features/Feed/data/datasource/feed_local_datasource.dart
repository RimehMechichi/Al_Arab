import 'package:hive/hive.dart';
import '../models/article_model.dart';

abstract class FeedLocalDataSource {
  Future<List<ArticleModel>> getCachedArticles();
  Future<void> cacheArticles(List<ArticleModel> articles);
  Future<void> saveArticle(ArticleModel article);
  Future<void> deleteArticle(String articleId);
  Future<ArticleModel?> getArticleById(String articleId);
  Future<List<ArticleModel>> getArticlesByCategory(String category);
  Future<void> toggleBookmark(String articleId, bool isBookmarked);
}

class FeedLocalDataSourceImpl extends FeedLocalDataSource {
  static const String articlesBoxName = 'articles';
  static const String bookmarksBoxName = 'bookmarked_articles';

  final Box<ArticleModel> _articlesBox;
  final Box<String> _bookmarksBox;

  FeedLocalDataSourceImpl({
    required Box<ArticleModel> articlesBox,
    required Box<String> bookmarksBox,
  }) : _articlesBox = articlesBox,
       _bookmarksBox = bookmarksBox;

  @override
  Future<List<ArticleModel>> getCachedArticles() async {
    try {
      final articles = _articlesBox.values.toList();
      return articles;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cacheArticles(List<ArticleModel> articles) async {
    try {
      // Clear existing articles
      await _articlesBox.clear();
      // Add new articles with their ID as key
      for (var article in articles) {
        await _articlesBox.put(article.id, article);
      }
    } catch (e) {
      throw Exception('Failed to cache articles: $e');
    }
  }

  @override
  Future<void> saveArticle(ArticleModel article) async {
    try {
      await _articlesBox.put(article.id, article);
    } catch (e) {
      throw Exception('Failed to save article: $e');
    }
  }

  @override
  Future<void> deleteArticle(String articleId) async {
    try {
      await _articlesBox.delete(articleId);
      await _bookmarksBox.delete(articleId);
    } catch (e) {
      throw Exception('Failed to delete article: $e');
    }
  }

  @override
  Future<ArticleModel?> getArticleById(String articleId) async {
    try {
      return _articlesBox.get(articleId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<ArticleModel>> getArticlesByCategory(String category) async {
    try {
      final articles = _articlesBox.values
          .where((article) => article.category == category)
          .toList();
      return articles;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> toggleBookmark(String articleId, bool isBookmarked) async {
    try {
      final article = _articlesBox.get(articleId);
      if (article != null) {
        final updatedArticle = article.copyWith(isBookmarked: isBookmarked);
        await _articlesBox.put(articleId, updatedArticle);

        if (isBookmarked) {
          await _bookmarksBox.put(articleId, articleId);
        } else {
          await _bookmarksBox.delete(articleId);
        }
      }
    } catch (e) {
      throw Exception('Failed to toggle bookmark: $e');
    }
  }
}
