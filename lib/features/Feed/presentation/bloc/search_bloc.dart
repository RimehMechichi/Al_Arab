import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/feed_repository.dart';
import '../../domain/repositories/search_history_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required this.feedRepository,
    required this.historyRepository,
  }) : super(const SearchInitial()) {
    on<LoadSearchPageEvent>(_onLoad);
    on<SubmitSearchEvent>(_onSubmit);
    on<ClearSearchHistoryEvent>(_onClearHistory);
  }

  final FeedRepository feedRepository;
  final SearchHistoryRepository historyRepository;

  Future<void> _onLoad(
    LoadSearchPageEvent event,
    Emitter<SearchState> emit,
  ) async {
    emit(const SearchLoading());
    try {
      final recent = await historyRepository.getRecentSearches();
      final suggestions = await feedRepository.getArticles(pageSize: 4);
      emit(SearchReady(recentQueries: recent, suggestedArticles: suggestions));
    } catch (error) {
      emit(SearchFailure(error.toString()));
    }
  }

  Future<void> _onSubmit(
    SubmitSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      add(const LoadSearchPageEvent());
      return;
    }

    emit(const SearchLoading());
    try {
      await historyRepository.saveSearch(query);
      final results = await feedRepository.searchArticles(query);
      final recent = await historyRepository.getRecentSearches();
      emit(
        SearchResults(query: query, recentQueries: recent, articles: results),
      );
    } catch (error) {
      emit(SearchFailure(error.toString()));
    }
  }

  Future<void> _onClearHistory(
    ClearSearchHistoryEvent event,
    Emitter<SearchState> emit,
  ) async {
    await historyRepository.clearRecentSearches();
    final suggestions = await feedRepository.getArticles(pageSize: 4);
    emit(SearchReady(recentQueries: const [], suggestedArticles: suggestions));
  }
}
