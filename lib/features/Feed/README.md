# Feed Feature - Implementation Guide

## Overview
This is a complete implementation of a Feed page with BLoC pattern, Hive local storage, and a modern UI design inspired by your screenshot.

## Features
- ✅ **BLoC Pattern**: Clean state management with events and states
- ✅ **Hive Local Storage**: Offline support with local caching
- ✅ **Category Filtering**: Filter articles by different categories
- ✅ **Search Functionality**: Search articles by title or subtitle
- ✅ **Bookmark System**: Save articles for later viewing
- ✅ **Infinite Scroll**: Load more articles as you scroll
- ✅ **Shimmer Loading**: Beautiful loading animations
- ✅ **Error Handling**: Graceful error states and fallbacks
- ✅ **Responsive Design**: Works on all screen sizes

## Project Structure

```
features/Feed/
├── data/
│   ├── datasource/
│   │   ├── feed_local_datasource.dart    # Hive database operations
│   │   └── feed_remote_datasource.dart   # API calls
│   ├── models/
│   │   └── article_model.dart            # Article model with Hive support
│   ├── repo/
│   │   └── feed_repository_impl.dart     # Repository implementation
│   └── sample/
│       └── sample_articles.dart          # Sample data for testing
├── domain/
│   ├── entities/
│   │   └── article_entity.dart           # Article entity
│   ├── repositories/
│   │   └── feed_repository.dart          # Repository interface
│   └── usecases/
│       └── feed_usecases.dart            # Use cases
└── presentation/
    ├── bloc/
    │   ├── feed_bloc.dart                # BLoC class
    │   ├── feed_event.dart               # Events
    │   └── feed_state.dart               # States
    ├── pages/
    │   └── feed_page.dart                # Main feed page
    └── widgets/
        ├── article_card.dart             # Article card widget
        ├── category_chip.dart            # Category chip widget
        └── article_shimmer.dart          # Shimmer loading widget
```

## Setup Instructions

### 1. Generate Hive Type Files
The article model uses Hive annotations. You need to generate the `.g.dart` file:

```bash
flutter pub run build_runner build
```

Or for watch mode:
```bash
flutter pub run build_runner watch
```

### 2. Initialize Hive in Main
Update your `main.dart`:

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'features/Feed/data/models/article_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapters
  Hive.registerAdapter(ArticleModelAdapter());
  
  // Open boxes
  await Hive.openBox<ArticleModel>('articles');
  await Hive.openBox<String>('bookmarked_articles');
  
  runApp(const MyApp());
}
```

### 3. Setup Dependency Injection
Update your `dependency_injection.dart` (or create one if it doesn't exist):

```dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'features/Feed/data/models/article_model.dart';
import 'features/Feed/data/datasource/feed_local_datasource.dart';
import 'features/Feed/data/datasource/feed_remote_datasource.dart';
import 'features/Feed/data/repo/feed_repository_impl.dart';
import 'features/Feed/domain/repositories/feed_repository.dart';
import 'features/Feed/presentation/bloc/feed_bloc.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // External
  getIt.registerSingleton<Dio>(Dio());
  
  // Data Sources
  getIt.registerSingleton<FeedLocalDataSource>(
    FeedLocalDataSourceImpl(
      articlesBox: Hive.box<ArticleModel>('articles'),
      bookmarksBox: Hive.box<String>('bookmarked_articles'),
    ),
  );
  
  getIt.registerSingleton<FeedRemoteDataSource>(
    FeedRemoteDataSourceImpl(dio: getIt<Dio>()),
  );
  
  // Repository
  getIt.registerSingleton<FeedRepository>(
    FeedRepositoryImpl(
      remoteDataSource: getIt<FeedRemoteDataSource>(),
      localDataSource: getIt<FeedLocalDataSource>(),
    ),
  );
  
  // BLoC
  getIt.registerSingleton<FeedBloc>(
    FeedBloc(feedRepository: getIt<FeedRepository>()),
  );
}
```

### 4. Provide BLoC in Your App
In your main app widget:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'lib/dependency_injection.dart';
import 'features/Feed/presentation/bloc/feed_bloc.dart';
import 'features/Feed/presentation/pages/feed_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Al Arab',
      theme: AppTheme.lightTheme(),
      home: BlocProvider(
        create: (context) => getIt<FeedBloc>(),
        child: const FeedPage(),
      ),
    );
  }
}
```

## Usage

### Using Sample Data
The project includes sample data for testing. Replace the API base URL in `feed_remote_datasource.dart`:

```dart
// For development with sample data, you can use:
@override
Future<List<ArticleModel>> fetchArticles({
  int page = 1,
  int pageSize = 20,
}) async {
  // Use sample data
  return SampleArticles.getPaginatedArticles(page, pageSize);
}
```

### Connect to Real API
Update `feed_remote_datasource.dart` with your actual API endpoint:

```dart
static const String baseUrl = 'https://your-api-domain.com';
```

## Customization

### Change Categories
Edit the categories list in `feed_page.dart`:

```dart
final List<String> categories = [
  'سياسة',
  'رياضة',
  'اقتصاد',
  'فن',
  'تكنولوجيا',
  // Add more categories
];
```

### Customize Colors
All colors use the theme defined in `core/theme/app_colors.dart`. Modify there for consistent styling.

### Adjust Spacing and Typography
Use the constants from `core/theme/app_spacing.dart` and `core/theme/app_text_styles.dart`.

## BLoC Events

- **FetchFeedEvent**: Fetch initial feed
- **FetchFeedByCategoryEvent**: Fetch articles by category
- **RefreshFeedEvent**: Refresh the entire feed
- **ToggleBookmarkEvent**: Add/remove bookmark
- **SearchArticlesEvent**: Search articles
- **LoadMoreArticlesEvent**: Load more articles (pagination)

## BLoC States

- **FeedInitial**: Initial state
- **FeedLoading**: Loading state
- **FeedLoaded**: Articles loaded successfully
- **FeedEmpty**: No articles found
- **FeedError**: Error occurred
- **BookmarkUpdated**: Bookmark state changed

## Testing

You can test the feed page with sample data without needing a backend API. The sample articles are provided in `data/sample/sample_articles.dart`.

## Notes

- Hive storage is local and persists between app sessions
- The BLoC automatically caches articles for offline access
- Bookmarks are stored separately in a dedicated box
- Search is performed on cached articles only
- The infinite scroll triggers loading when reaching 500 pixels from the bottom

## Future Enhancements

- [ ] Add comment system
- [ ] Share articles
- [ ] Add notifications for new articles
- [ ] Implement read later feature
- [ ] Add video support in articles
- [ ] Implement custom article filters
- [ ] Add article recommendations

