import '../entities/article_entity.dart';
import '../repositories/feed_repository.dart';

abstract class GetArticlesUseCase {
  Future<List<ArticleEntity>> call({int page = 1, int pageSize = 20});
}

class GetArticlesUseCaseImpl extends GetArticlesUseCase {
  final FeedRepository repository;

  GetArticlesUseCaseImpl(this.repository);

  @override
  Future<List<ArticleEntity>> call({int page = 1, int pageSize = 20}) async {
    return await repository.getArticles(page: page, pageSize: pageSize);
  }
}

abstract class GetArticlesByCategoryUseCase {
  Future<List<ArticleEntity>> call({
    required String category,
    int page = 1,
    int pageSize = 20,
  });
}

class GetArticlesByCategoryUseCaseImpl extends GetArticlesByCategoryUseCase {
  final FeedRepository repository;

  GetArticlesByCategoryUseCaseImpl(this.repository);

  @override
  Future<List<ArticleEntity>> call({
    required String category,
    int page = 1,
    int pageSize = 20,
  }) async {
    return await repository.getArticlesByCategory(
      category: category,
      page: page,
      pageSize: pageSize,
    );
  }
}

abstract class ToggleBookmarkUseCase {
  Future<void> call({required String articleId, required bool isBookmarked});
}

class ToggleBookmarkUseCaseImpl extends ToggleBookmarkUseCase {
  final FeedRepository repository;

  ToggleBookmarkUseCaseImpl(this.repository);

  @override
  Future<void> call({
    required String articleId,
    required bool isBookmarked,
  }) async {
    return await repository.toggleBookmark(articleId, isBookmarked);
  }
}
