import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/core.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';

class HiveFeedPage extends StatefulWidget {
  const HiveFeedPage({super.key});

  @override
  State<HiveFeedPage> createState() => _HiveFeedPageState();
}

class _HiveFeedPageState extends State<HiveFeedPage> {
  static const _home = 'الرئيسية';
  static const _tabs = [_home, 'تونس', 'العالم', 'اقتصاد'];
  String _selectedTab = _home;

  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(const FetchFeedEvent());
  }

  void _selectTab(String tab) {
    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);
    context.read<FeedBloc>().add(
      tab == _home
          ? const FetchFeedEvent()
          : FetchFeedByCategoryEvent(category: tab),
    );
  }

  Future<void> _refresh() async {
    context.read<FeedBloc>().add(
      _selectedTab == _home
          ? const RefreshFeedEvent()
          : FetchFeedByCategoryEvent(category: _selectedTab),
    );
    await context.read<FeedBloc>().stream.firstWhere(
      (state) =>
          state is FeedLoaded || state is FeedEmpty || state is FeedError,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary,
        systemNavigationBarColor: AppColors.surface,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              _Masthead(
                tabs: _tabs,
                selectedTab: _selectedTab,
                onSelected: _selectTab,
              ),
              Expanded(
                child: BlocBuilder<FeedBloc, FeedState>(
                  builder: (context, state) {
                    return switch (state) {
                      FeedLoaded() => _FeedList(
                        articles: state.articles,
                        onRefresh: _refresh,
                      ),
                      FeedEmpty() => _FeedMessage(
                        icon: Icons.article_outlined,
                        message: 'لا توجد أخبار في هذا القسم حالياً',
                        action: _refresh,
                      ),
                      FeedError() => _FeedMessage(
                        icon: Icons.cloud_off_outlined,
                        message: 'تعذر تحميل الأخبار المحفوظة',
                        action: _refresh,
                      ),
                      _ => const _FeedSkeleton(),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  final List<String> tabs;
  final String selectedTab;
  final ValueChanged<String> onSelected;

  const _Masthead({
    required this.tabs,
    required this.selectedTab,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 112,
          child: Column(
            children: [
              const Expanded(
                child: Center(
                  child: Text(
                    'العرب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .2,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: Row(
                  children: tabs.map((tab) {
                    final selected = selectedTab == tab;
                    return Expanded(
                      child: InkWell(
                        onTap: () => onSelected(tab),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              tab,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white60,
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: selected ? 50 : 0,
                              height: 2,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedList extends StatelessWidget {
  final List<ArticleEntity> articles;
  final RefreshCallback onRefresh;

  const _FeedList({required this.articles, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: articles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final article = articles[index];
          return GestureDetector(
            onTap: () => context.pushNamed(
              AppRoutes.article,
              pathParameters: {'id': article.id},
              extra: article,
            ),
            child: index == 0
                ? _FeaturedArticle(article: article)
                : _CompactArticle(article: article),
          );
        },
      ),
    );
  }
}

class _FeaturedArticle extends StatelessWidget {
  final ArticleEntity article;

  const _FeaturedArticle({required this.article});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 156,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFFAAA6A6),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFB9B5B5), Color(0xFF9B9898)],
              ),
            ),
          ),
          const Center(
            child: Icon(Icons.public, size: 46, color: Color(0x33FFFFFF)),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: _CategoryBadge(article.category),
          ),
          Positioned(top: 7, left: 7, child: _BookmarkButton(article: article)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              color: const Color(0xA6605E5E),
              child: Text(
                article.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactArticle extends StatelessWidget {
  final ArticleEntity article;

  const _CompactArticle({required this.article});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 98),
      padding: const EdgeInsets.fromLTRB(13, 10, 11, 11),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryBadge(article.category),
              const Spacer(),
              _BookmarkButton(article: article, compact: true),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            article.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${article.author} · ${_relativeTime(article.publishedAt)}',
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String label;

  const _CategoryBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  final ArticleEntity article;
  final bool compact;

  const _BookmarkButton({required this.article, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      constraints: BoxConstraints.tightFor(
        width: compact ? 28 : 34,
        height: compact ? 28 : 34,
      ),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      style: compact
          ? null
          : IconButton.styleFrom(backgroundColor: const Color(0xCCFFFFFF)),
      tooltip: article.isBookmarked ? 'إزالة من المحفوظات' : 'حفظ الخبر',
      onPressed: () => context.read<FeedBloc>().add(
        ToggleBookmarkEvent(
          articleId: article.id,
          isBookmarked: !article.isBookmarked,
        ),
      ),
      icon: Icon(
        article.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
        size: compact ? 18 : 19,
        color: article.isBookmarked
            ? AppColors.primary
            : AppColors.textSecondary,
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final Future<void> Function() action;

  const _FeedMessage({
    required this.icon,
    required this.message,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.textHint),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            TextButton(onPressed: action, child: const Text('إعادة المحاولة')),
          ],
        ),
      ),
    );
  }
}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: List.generate(
        4,
        (index) => Container(
          height: index == 0 ? 156 : 98,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: index == 0 ? const Color(0xFFB8B4B4) : Colors.white70,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

String _relativeTime(DateTime publishedAt) {
  final difference = DateTime.now().difference(publishedAt);
  if (difference.inMinutes < 60) return 'منذ ${difference.inMinutes} دقيقة';
  if (difference.inHours < 24) return 'منذ ${difference.inHours} ساعات';
  return 'منذ ${difference.inDays} يوم';
}
