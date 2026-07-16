# Testing Guide - Feed Feature

## Unit Tests

### Test BLoC
Create `test/features/feed/presentation/bloc/feed_bloc_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:alarab/features/Feed/domain/entities/article_entity.dart';
import 'package:alarab/features/Feed/domain/repositories/feed_repository.dart';
import 'package:alarab/features/Feed/presentation/bloc/feed_bloc.dart';

// Mock
class MockFeedRepository extends Mock implements FeedRepository {}

void main() {
  late FeedBloc feedBloc;
  late MockFeedRepository mockFeedRepository;

  setUp(() {
    mockFeedRepository = MockFeedRepository();
    feedBloc = FeedBloc(feedRepository: mockFeedRepository);
  });

  tearDown(() {
    feedBloc.close();
  });

  group('FeedBloc', () {
    final testArticles = [
      const ArticleEntity(
        id: '1',
        title: 'Test Article',
        subtitle: 'Subtitle',
        description: 'Description',
        imageUrl: 'https://example.com/image.jpg',
        category: 'Test',
        author: 'Author',
        publishedAt: DateTime.now,
      ),
    ];

    blocTest<FeedBloc, FeedState>(
      'emits [FeedLoading, FeedLoaded] when FetchFeedEvent is added',
      build: () {
        when(mockFeedRepository.getArticles()).thenAnswer(
          (_) async => testArticles,
        );
        return feedBloc;
      },
      act: (bloc) => bloc.add(const FetchFeedEvent()),
      expect: () => [
        isA<FeedLoading>(),
        isA<FeedLoaded>()
            .having((state) => state.articles, 'articles', testArticles),
      ],
    );

    blocTest<FeedBloc, FeedState>(
      'emits [FeedLoading, FeedEmpty] when no articles found',
      build: () {
        when(mockFeedRepository.getArticles()).thenAnswer(
          (_) async => [],
        );
        return feedBloc;
      },
      act: (bloc) => bloc.add(const FetchFeedEvent()),
      expect: () => [
        isA<FeedLoading>(),
        isA<FeedEmpty>(),
      ],
    );

    blocTest<FeedBloc, FeedState>(
      'emits [FeedLoading, FeedError] when repository throws',
      build: () {
        when(mockFeedRepository.getArticles()).thenThrow(
          Exception('Test error'),
        );
        return feedBloc;
      },
      act: (bloc) => bloc.add(const FetchFeedEvent()),
      expect: () => [
        isA<FeedLoading>(),
        isA<FeedError>(),
      ],
    );
  });
}
```

## Widget Tests

### Test Article Card
Create `test/features/feed/presentation/widgets/article_card_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alarab/features/Feed/domain/entities/article_entity.dart';
import 'package:alarab/features/Feed/presentation/widgets/article_card.dart';

void main() {
  group('ArticleCard Widget Tests', () {
    final testArticle = ArticleEntity(
      id: '1',
      title: 'Test Article Title',
      subtitle: 'Test Subtitle',
      description: 'Test Description',
      imageUrl: 'https://via.placeholder.com/400x300',
      category: 'Test Category',
      author: 'Test Author',
      publishedAt: DateTime.now(),
    );

    testWidgets('ArticleCard displays article information',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(
              article: testArticle,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Article Title'), findsOneWidget);
      expect(find.text('Test Subtitle'), findsOneWidget);
      expect(find.text('Test Category'), findsOneWidget);
      expect(find.text('Test Author'), findsOneWidget);
    });

    testWidgets('ArticleCard calls onTap callback when tapped',
        (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(
              article: testArticle,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GestureDetector));
      expect(tapped, isTrue);
    });

    testWidgets('ArticleCard shows bookmark icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(
              article: testArticle,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    });
  });
}
```

## Integration Tests

### Test Feed Page
Create `test/features/feed/presentation/pages/feed_page_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:alarab/core/core.dart';
import 'package:alarab/features/Feed/domain/entities/article_entity.dart';
import 'package:alarab/features/Feed/presentation/bloc/feed_bloc.dart';
import 'package:alarab/features/Feed/presentation/pages/feed_page.dart';

class MockFeedBloc extends Mock implements FeedBloc {}

void main() {
  group('FeedPage Integration Tests', () {
    late MockFeedBloc mockFeedBloc;

    setUp(() {
      mockFeedBloc = MockFeedBloc();
      // Setup default state
      when(mockFeedBloc.state).thenReturn(const FeedInitial());
    });

    testWidgets('FeedPage displays articles when loaded',
        (WidgetTester tester) async {
      final testArticles = [
        ArticleEntity(
          id: '1',
          title: 'Test Article',
          subtitle: 'Subtitle',
          description: 'Description',
          imageUrl: 'https://via.placeholder.com/400x300',
          category: 'Test',
          author: 'Author',
          publishedAt: DateTime.now(),
        ),
      ];

      when(mockFeedBloc.state).thenReturn(
        FeedLoaded(articles: testArticles),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<FeedBloc>.value(
            value: mockFeedBloc,
            child: const FeedPage(),
          ),
        ),
      );

      expect(find.text('Test Article'), findsWidgets);
    });

    testWidgets('FeedPage shows loading indicator when loading',
        (WidgetTester tester) async {
      when(mockFeedBloc.state).thenReturn(const FeedLoading());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<FeedBloc>.value(
            value: mockFeedBloc,
            child: const FeedPage(),
          ),
        ),
      );

      // Should show shimmer loading
      await tester.pumpAndSettle();
    });

    testWidgets('FeedPage shows error when loading fails',
        (WidgetTester tester) async {
      when(mockFeedBloc.state).thenReturn(
        const FeedError('Failed to load articles'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<FeedBloc>.value(
            value: mockFeedBloc,
            child: const FeedPage(),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });
}
```

## Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/feed/presentation/bloc/feed_bloc_test.dart

# Run with coverage
flutter test --coverage
```

## Test Dependencies

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^6.4.0
  bloc_test: ^9.1.0
```

Generate mocks:
```bash
flutter pub run build_runner build
```
