# Quick Start Guide - Feed Feature

## Complete Setup in 5 Steps

### Step 1: Install Dependencies
Make sure your `pubspec.yaml` has all required packages. Check the Feed README for the full list.

```bash
flutter pub get
```

### Step 2: Generate Hive Code
Generate the Hive adapter for ArticleModel:

```bash
flutter pub run build_runner build
```

### Step 3: Update main.dart
Replace your `main.dart` with the content from `main_example.dart`:

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'features/Feed/data/models/article_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapter
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(ArticleModelAdapter());
  }
  
  // Open boxes
  await Hive.openBox<ArticleModel>('articles');
  await Hive.openBox<String>('bookmarked_articles');
  
  await setupServiceLocator();
  
  runApp(const MyApp());
}
```

### Step 4: Provide BLoC
In your app widget, wrap FeedPage with BlocProvider:

```dart
BlocProvider<FeedBloc>(
  create: (context) => getIt<FeedBloc>(),
  child: const FeedPage(),
),
```

### Step 5: Run the App
```bash
flutter run
```

## Testing with Sample Data

The app comes with sample data. To use it in development:

1. Update `feed_remote_datasource.dart`:
```dart
@override
Future<List<ArticleModel>> fetchArticles({
  int page = 1,
  int pageSize = 20,
}) async {
  // Return sample data
  return SampleArticles.getPaginatedArticles(page, pageSize);
}
```

2. Do the same for other fetch methods

## Common Issues & Solutions

### Issue: "ArticleModelAdapter not registered"
**Solution**: Make sure you called `Hive.registerAdapter(ArticleModelAdapter())` in main.dart

### Issue: "Box not found"
**Solution**: Ensure you opened the boxes before using them:
```dart
await Hive.openBox<ArticleModel>('articles');
```

### Issue: "Build runner not generating .g.dart file"
**Solution**: Run with clean:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build
```

### Issue: "Blank screen when app starts"
**Solution**: Verify the FeedBloc is properly provided with BlocProvider

## Features You Can Use

### 1. Load Feed
```dart
context.read<FeedBloc>().add(const FetchFeedEvent());
```

### 2. Filter by Category
```dart
context.read<FeedBloc>().add(
  FetchFeedByCategoryEvent(category: 'سياسة'),
);
```

### 3. Search Articles
```dart
context.read<FeedBloc>().add(
  SearchArticlesEvent('كلمة البحث'),
);
```

### 4. Toggle Bookmark
```dart
context.read<FeedBloc>().add(
  ToggleBookmarkEvent(
    articleId: article.id,
    isBookmarked: true,
  ),
);
```

### 5. Refresh Feed
```dart
context.read<FeedBloc>().add(const RefreshFeedEvent());
```

## UI Features

### ✅ Article Card
- Article image with fade-in loading
- Category badge in top-right
- Bookmark button in top-left
- Title, subtitle, and description
- Author name and publication date
- View count

### ✅ Category Chips
- Scrollable category list
- Selected state styling
- Tap to filter by category

### ✅ Shimmer Loading
- Beautiful loading animation
- Shows while fetching data

### ✅ Error States
- User-friendly error messages
- Retry button

### ✅ Search
- In-app search functionality
- Real-time filtering

### ✅ Infinite Scroll
- Automatic load more
- Pagination support

## Customization Examples

### Change App Colors
Edit `core/theme/app_colors.dart`:
```dart
static const Color primary = Color(0xFF9C1B20); // Your color
```

### Add More Categories
In `feed_page.dart`:
```dart
final List<String> categories = [
  'سياسة',
  'رياضة',
  'فئة جديدة', // Add here
];
```

### Adjust Card Height
In `article_card.dart`:
```dart
ClipRRect(
  // ...
  child: Container(
    height: 200, // Change height
    width: double.infinity,
```

## Next Steps

1. **Connect Real API**: Update the base URL in `feed_remote_datasource.dart`
2. **Add Article Detail Page**: Navigate from article card to detail view
3. **Implement Bookmarks Page**: Show saved articles
4. **Add Notifications**: Notify users of new articles
5. **Implement Sharing**: Add share functionality

## Support

For issues or questions, refer to the main README in `features/Feed/README.md`
