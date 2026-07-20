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
  static const _tabs = ['رأي', 'اقتصاد', 'سياسة', _home];
  String _selectedTab = _home;

  // Replace with your real breaking-news feed / bloc state.
  static const _breakingNews =
      'عاجل: جولة جديدة من أستانة لبحث اللجنة الدستورية السورية';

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
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                const _TopBar(),
                _BreakingNewsBanner(text: _breakingNews),
                _CategoryTabs(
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
          bottomNavigationBar: const _BottomNavBar(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: search — logo — menu
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          _RoundIconButton(icon: Icons.search, onTap: () {}),
          const Spacer(),
          Text(
            'العرب',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: .2,
            ),
          ),
          const Spacer(),
          _RoundIconButton(icon: Icons.menu, onTap: () {}),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Breaking news banner
// ---------------------------------------------------------------------------
class _BreakingNewsBanner extends StatelessWidget {
  final String text;

  const _BreakingNewsBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category tabs (pill-style, selected = filled black)
// ---------------------------------------------------------------------------
class _CategoryTabs extends StatelessWidget {
  final List<String> tabs;
  final String selectedTab;
  final ValueChanged<String> onSelected;

  const _CategoryTabs({
    required this.tabs,
    required this.selectedTab,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final selected = tab == selectedTab;
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelected(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.textPrimary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feed list: featured card + "أهم العناوين" headlines list
// ---------------------------------------------------------------------------
class _FeedList extends StatelessWidget {
  final List<ArticleEntity> articles;
  final RefreshCallback onRefresh;

  const _FeedList({required this.articles, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();

    final featured = articles.first;
    final rest = articles.skip(1).toList();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          _FeaturedArticle(article: featured),
          const SizedBox(height: 22),
          Text(
            'أهم العناوين',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          ...rest.map(
            (article) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () => context.pushNamed(
                  AppRoutes.article,
                  pathParameters: {'id': article.id},
                  extra: article,
                ),
                child: _HeadlineTile(article: article),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedArticle extends StatelessWidget {
  final ArticleEntity article;

  const _FeaturedArticle({required this.article});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        AppRoutes.article,
        pathParameters: {'id': article.id},
        extra: article,
      ),
      child: Container(
        height: 200,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A2A28), Color(0xFF1C1210)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'تحليل',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 5),
                    CircleAvatar(radius: 2.5, backgroundColor: Colors.white),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      article.category,
                      style: const TextStyle(
                        color: Color(0xFFD9A441),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.title,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeadlineTile extends StatelessWidget {
  final ArticleEntity article;

  const _HeadlineTile({required this.article});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                article.category,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                article.title,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.5,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _relativeTime(article.publishedAt),
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 88,
            height: 88,
            color: const Color(0xFF2E2A29),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Empty / error / skeleton states
// ---------------------------------------------------------------------------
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
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: const Color(0xFFDAD6D6),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 22),
        ...List.generate(
          3,
          (index) => Container(
            height: 88,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation bar
// ---------------------------------------------------------------------------
class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    const items = [
      _NavItem(icon: Icons.home, label: 'الرئيسية'),
      _NavItem(icon: Icons.grid_view_outlined, label: 'الأقسام'),
      _NavItem(icon: Icons.play_circle_outline, label: 'فيديو'),
      _NavItem(icon: Icons.bookmark_border, label: 'محفوظاتي'),
      _NavItem(icon: Icons.person_outline, label: 'حسابي'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < items.length; i++)
              _BottomNavButton(item: items[i], selected: i == 0),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({required this.icon, required this.label});
}

class _BottomNavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;

  const _BottomNavButton({required this.item, required this.selected});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textHint;
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10.5,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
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