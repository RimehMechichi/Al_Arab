import 'package:alarab/features/Feed/domain/entities/article_entity.dart';
import 'package:alarab/features/Feed/domain/repositories/feed_repository.dart';
import 'package:alarab/features/Feed/domain/repositories/search_history_repository.dart';
import 'package:alarab/features/Feed/presentation/bloc/search_bloc.dart';
import 'package:alarab/features/Feed/presentation/bloc/search_event.dart';
import 'package:alarab/features/Feed/presentation/bloc/search_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('submit search persists query and returns cached matching articles', () async {
    final history = _MemorySearchHistoryRepository();
    final article = ArticleEntity(
      id: 'opinion-1',
      title: 'مستقبل الاقتصاد العربي',
      subtitle: 'رؤية اقتصادية',
      description: 'تحليل',
      imageUrl: '',
      category: 'رأي',
      author: 'كاتب العرب',
      publishedAt: DateTime(2026),
      tags: const ['اقتصاد'],
    );
    final bloc = SearchBloc(
      feedRepository: _MemoryFeedRepository([article]),
      historyRepository: history,
    );

    bloc.add(const SubmitSearchEvent('الاقتصاد'));
    final result = await bloc.stream.firstWhere((state) => state is SearchResults)
        as SearchResults;

    expect(result.articles, [article]);
    expect(result.recentQueries, ['الاقتصاد']);
    expect(history.queries, ['الاقتصاد']);
    await bloc.close();
  });
}

class _MemorySearchHistoryRepository implements SearchHistoryRepository {
  final List<String> queries = [];

  @override
  Future<void> clearRecentSearches() async => queries.clear();

  @override
  Future<List<String>> getRecentSearches() async => List.of(queries.reversed);

  @override
  Future<void> saveSearch(String query) async {
    queries.remove(query);
    queries.add(query);
  }
}

class _MemoryFeedRepository implements FeedRepository {
  _MemoryFeedRepository(this.articles);

  final List<ArticleEntity> articles;

  @override
  Future<List<ArticleEntity>> searchArticles(String query) async => articles
      .where((article) => article.title.contains(query))
      .toList();

  @override
  Future<List<ArticleEntity>> getArticles({int page = 1, int pageSize = 20}) async =>
      articles.take(pageSize).toList();

  @override
  Future<List<ArticleEntity>> getArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  }) async => articles.where((article) => article.category == category).toList();

  @override
  Future<List<ArticleEntity>> getCachedArticles() async => articles;

  @override
  Future<ArticleEntity> getArticleDetail(String articleId) async =>
      articles.firstWhere((article) => article.id == articleId);

  @override
  Future<void> cacheArticles(List<ArticleEntity> articles) async {}

  @override
  Future<void> toggleBookmark(String articleId, bool isBookmarked) async {}
}
