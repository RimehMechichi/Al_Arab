import 'package:equatable/equatable.dart';
import '../../domain/entities/article_entity.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {
  const FeedInitial();
}

class FeedLoading extends FeedState {
  const FeedLoading();
}

class FeedLoaded extends FeedState {
  final List<ArticleEntity> articles;
  final bool hasReachedMax;
  final int currentPage;

  const FeedLoaded({
    required this.articles,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  FeedLoaded copyWith({
    List<ArticleEntity>? articles,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return FeedLoaded(
      articles: articles ?? this.articles,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [articles, hasReachedMax, currentPage];
}

class FeedError extends FeedState {
  final String message;

  const FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

class FeedEmpty extends FeedState {
  const FeedEmpty();
}

class BookmarkUpdated extends FeedState {
  final String articleId;
  final bool isBookmarked;

  const BookmarkUpdated({required this.articleId, required this.isBookmarked});

  @override
  List<Object?> get props => [articleId, isBookmarked];
}
