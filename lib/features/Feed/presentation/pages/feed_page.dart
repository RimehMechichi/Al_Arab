import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/core.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/article_card.dart';
import '../widgets/article_shimmer.dart';
import '../widgets/category_chip.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  final List<String> categories = [
    'سياسة',
    'رياضة',
    'اقتصاد',
    'فن',
    'تكنولوجيا',
    'علوم',
    'الرئيسية',
  ];

  String selectedCategory = 'الرئيسية';
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Fetch initial feed
    context.read<FeedBloc>().add(const FetchFeedEvent());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      context.read<FeedBloc>().add(const LoadMoreArticlesEvent());
    }
  }

  void _onCategorySelected(String category) {
    setState(() {
      selectedCategory = category;
      isSearching = false;
      _searchController.clear();
    });

    if (category == 'الرئيسية') {
      context.read<FeedBloc>().add(const FetchFeedEvent());
    } else {
      context.read<FeedBloc>().add(
        FetchFeedByCategoryEvent(category: category),
      );
    }
  }

  void _onSearch(String query) {
    if (query.isEmpty) {
      setState(() => isSearching = false);
      _onCategorySelected(selectedCategory);
    } else {
      setState(() => isSearching = true);
      context.read<FeedBloc>().add(SearchArticlesEvent(query));
    }
  }

  void _onRefresh() {
    context.read<FeedBloc>().add(const RefreshFeedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Custom App Bar
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            toolbarHeight: isSearching ? 120 : 80,
            title: Align(
              alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
              child: Text(
                isSearching ? 'بحث' : 'العرب',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            actions: [
              if (!isSearching)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _onRefresh,
                    tooltip: 'تحديث',
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        isSearching = false;
                        _searchController.clear();
                      });
                      _onCategorySelected(selectedCategory);
                    },
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                color: AppColors.primary,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (isSearching)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearch,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'ابحث عن أخبار...',
                            hintStyle: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Colors.white30,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Colors.white30,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.white),
                            ),
                            filled: true,
                            fillColor: Colors.white10,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    if (!isSearching)
                      SizedBox(
                        height: 50,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenPadding,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                for (int i = 0; i < categories.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSpacing.sm,
                                    ),
                                    child: CategoryChip(
                                      category: categories[i],
                                      isSelected:
                                          selectedCategory == categories[i],
                                      onTap: () =>
                                          _onCategorySelected(categories[i]),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Feed Content
          BlocBuilder<FeedBloc, FeedState>(
            builder: (context, state) {
              if (state is FeedLoading) {
                return SliverFillRemaining(
                  child: SingleChildScrollView(child: FeedLoadingWidget()),
                );
              } else if (state is FeedEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.newspaper,
                          size: 80,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          isSearching
                              ? 'لا توجد نتائج بحث'
                              : 'لا توجد أخبار متاحة',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ElevatedButton.icon(
                          onPressed: _onRefresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('حاول مرة أخرى'),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is FeedError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 80,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ElevatedButton.icon(
                          onPressed: _onRefresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('حاول مرة أخرى'),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is FeedLoaded) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < state.articles.length) {
                        final article = state.articles[index];
                        return ArticleCard(
                          article: article,
                          onTap: () {
                            context.pushNamed(
                              AppRoutes.article,
                              pathParameters: {'id': article.id},
                              extra: article,
                            );
                          },
                          onBookmarkToggle: (isBookmarked) {
                            context.read<FeedBloc>().add(
                              ToggleBookmarkEvent(
                                articleId: article.id,
                                isBookmarked: isBookmarked,
                              ),
                            );
                          },
                        );
                      } else if (!state.hasReachedMax) {
                        // Show loading indicator when reaching the end
                        return const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        );
                      } else {
                        // Show end of feed message
                        return Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Center(
                            child: Text(
                              'لا توجد أخبار إضافية',
                              style: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }
                    },
                    childCount: state.hasReachedMax
                        ? state.articles.length
                        : state.articles.length + 1,
                  ),
                );
              }

              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onRefresh,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
