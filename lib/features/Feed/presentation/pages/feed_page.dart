import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/article_card.dart';
import '../../../../shared/widgets/loaders.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late ScrollController _scrollController;
  String _selectedCategory = 'الرئيسية';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'الرئيسية',
    'سياسة',
    'اقتصاد',
    'رياضة',
    'ثقافة',
    'تكنولوجيا',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    context.read<FeedBloc>().add(const FetchFeedEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<FeedBloc>().add(const LoadMoreArticlesEvent());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<FeedBloc>();
    bloc.add(const RefreshFeedEvent());
    await bloc.stream.firstWhere(
      (state) => state is FeedLoaded || state is FeedEmpty || state is FeedError,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // iOS-style Search Bar
            _buildSearchBar(),
            // Category Pills
            _buildCategoryPills(),
            // Feed Content
            Expanded(
              child: BlocBuilder<FeedBloc, FeedState>(
                builder: (context, state) {
                  if (state is FeedLoading) {
                    return const _FeedSkeleton();
                  } else if (state is FeedEmpty) {
                    return EmptyState(
                      title: 'No articles found',
                      message: 'Try adjusting your search or filters',
                      icon: Icons.search_off_outlined,
                      buttonText: 'Refresh',
                      onButtonPressed: _onRefresh,
                    );
                  } else if (state is FeedError) {
                    return ErrorState(
                      title: 'Oops!',
                      message: state.message,
                      onRetry: _onRefresh,
                    );
                  } else if (state is FeedLoaded) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      color: AppColors.primary,
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: state.hasReachedMax
                            ? state.articles.length
                            : state.articles.length + 1,
                        itemBuilder: (context, index) {
                          if (index < state.articles.length) {
                            final article = state.articles[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ArticleCard(
                                article: article,
                                onTap: () => context.pushNamed(
                                  AppRoutes.article,
                                  pathParameters: {'id': article.id},
                                  extra: article,
                                ),
                                onBookmarkToggle: (isBookmarked) {
                                  context.read<FeedBloc>().add(
                                    ToggleBookmarkEvent(
                                      articleId: article.id,
                                      isBookmarked: isBookmarked,
                                    ),
                                  );
                                },
                              ),
                            );
                          } else {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  if (query.isNotEmpty) {
                    context.read<FeedBloc>().add(SearchArticlesEvent(query));
                  } else {
                    context.read<FeedBloc>().add(const FetchFeedEvent());
                  }
                },
                style: TextStyle(fontSize: 17, color: colors.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search articles...',
                  hintStyle: TextStyle(color: colors.onSurfaceVariant),
                  prefixIcon: Icon(
                    Icons.search,
                    color: colors.onSurfaceVariant,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            context.read<FeedBloc>().add(const FetchFeedEvent());
                          },
                          icon: Icon(
                            Icons.cancel,
                            color: colors.onSurfaceVariant,
                            size: 20,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPills() {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = category);
              if (category == 'الرئيسية') {
                context.read<FeedBloc>().add(const FetchFeedEvent());
              } else {
                context.read<FeedBloc>().add(
                  FetchFeedByCategoryEvent(category: category),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : colors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : colors.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          height: 180,
        );
      },
    );
  }
}
