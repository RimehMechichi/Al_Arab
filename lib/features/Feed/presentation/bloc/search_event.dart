import 'package:equatable/equatable.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class LoadSearchPageEvent extends SearchEvent {
  const LoadSearchPageEvent();
}

class SubmitSearchEvent extends SearchEvent {
  const SubmitSearchEvent(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class ClearSearchHistoryEvent extends SearchEvent {
  const ClearSearchHistoryEvent();
}
