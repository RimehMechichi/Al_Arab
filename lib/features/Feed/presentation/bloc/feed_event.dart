import 'package:equatable/equatable.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class FetchFeedEvent extends FeedEvent {
  final int page;
  final int pageSize;

  const FetchFeedEvent({this.page = 1, this.pageSize = 20});

  @override
  List<Object?> get props => [page, pageSize];
}

class FetchFeedByCategoryEvent extends FeedEvent {
  final String category;
  final int page;
  final int pageSize;

  const FetchFeedByCategoryEvent({
    required this.category,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [category, page, pageSize];
}

class FetchPersonalizedFeedEvent extends FeedEvent {
  final List<String> categories;

  const FetchPersonalizedFeedEvent(this.categories);

  @override
  List<Object?> get props => [categories];
}

class FetchOpinionArticlesEvent extends FeedEvent {
  const FetchOpinionArticlesEvent({this.topic});

  final String? topic;

  @override
  List<Object?> get props => [topic];
}

class RefreshFeedEvent extends FeedEvent {
  const RefreshFeedEvent();
}

class ToggleBookmarkEvent extends FeedEvent {
  final String articleId;
  final bool isBookmarked;

  const ToggleBookmarkEvent({
    required this.articleId,
    required this.isBookmarked,
  });

  @override
  List<Object?> get props => [articleId, isBookmarked];
}

class SearchArticlesEvent extends FeedEvent {
  final String query;

  const SearchArticlesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadMoreArticlesEvent extends FeedEvent {
  const LoadMoreArticlesEvent();
}
