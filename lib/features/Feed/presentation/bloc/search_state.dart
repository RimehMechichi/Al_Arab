import 'package:equatable/equatable.dart';

import '../../domain/entities/article_entity.dart';

sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {
  const SearchInitial();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchReady extends SearchState {
  const SearchReady({
    required this.recentQueries,
    required this.suggestedArticles,
  });

  final List<String> recentQueries;
  final List<ArticleEntity> suggestedArticles;

  @override
  List<Object?> get props => [recentQueries, suggestedArticles];
}

class SearchResults extends SearchState {
  const SearchResults({
    required this.query,
    required this.recentQueries,
    required this.articles,
  });

  final String query;
  final List<String> recentQueries;
  final List<ArticleEntity> articles;

  @override
  List<Object?> get props => [query, recentQueries, articles];
}

class SearchFailure extends SearchState {
  const SearchFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
