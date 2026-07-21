import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import 'features/Feed/feed.dart';

final getIt = GetIt.instance;

/// Registers the Hive-backed feed dependencies after the boxes are opened.
void setupServiceLocator({
  required Box<ArticleModel> articlesBox,
  required Box<String> bookmarksBox,
  required Box<String> recentSearchesBox,
}) {
  if (getIt.isRegistered<FeedBloc>()) return;

  getIt.registerSingleton<FeedLocalDataSource>(
    FeedLocalDataSourceImpl(
      articlesBox: articlesBox,
      bookmarksBox: bookmarksBox,
    ),
  );
  getIt.registerSingleton<FeedRepository>(
    HiveFeedRepository(localDataSource: getIt<FeedLocalDataSource>()),
  );
  getIt.registerFactory<FeedBloc>(
    () => FeedBloc(feedRepository: getIt<FeedRepository>()),
  );
  getIt.registerSingleton<SearchHistoryRepository>(
    HiveSearchHistoryRepository(recentSearchesBox),
  );
  getIt.registerFactory<SearchBloc>(
    () => SearchBloc(
      feedRepository: getIt<FeedRepository>(),
      historyRepository: getIt<SearchHistoryRepository>(),
    ),
  );
}
