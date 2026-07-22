import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core.dart';
import '../../../../core/preferences/interest_preferences.dart';
import '../../../Auth/auth.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';

class HiveFeedPage extends StatefulWidget {
  const HiveFeedPage({super.key, this.initialSection});

  final String? initialSection;

  @override
  State<HiveFeedPage> createState() => _HiveFeedPageState();
}

class _HiveFeedPageState extends State<HiveFeedPage> {
  static const _home = 'الرئيسية';
  List<String> _tabs = const [_home];
  List<String> _interests = const [];
  String _selectedTab = _home;
  String? _menuSection;

  // Replace with your real breaking-news feed / bloc state.
  static const _breakingNews =
      'عاجل: جولة جديدة من أستانة لبحث اللجنة الدستورية السورية';

  @override
  void initState() {
    super.initState();
    _menuSection = _normalizedSection(widget.initialSection);
    _selectedTab = _menuSection ?? _home;
    InterestPreferences.changes.addListener(_onInterestsChanged);
    _loadPersonalizedFeed();
  }

  @override
  void didUpdateWidget(covariant HiveFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final section = _normalizedSection(widget.initialSection);
    if (section == _menuSection) return;
    _menuSection = section;
    _selectedTab = section ?? _home;
    _applyInterests(_interests);
  }

  @override
  void dispose() {
    InterestPreferences.changes.removeListener(_onInterestsChanged);
    super.dispose();
  }

  void _onInterestsChanged() {
    _applyInterests(InterestPreferences.changes.value);
  }

  Future<void> _loadPersonalizedFeed() async {
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : null;
    final interests = await InterestPreferences.load(userId: userId);
    if (!mounted) return;
    _applyInterests(interests);
  }

  void _applyInterests(List<String> interests) {
    if (!mounted) return;
    setState(() {
      _interests = interests;
      _tabs = {
        ...interests,
        if (_menuSection != null) _menuSection!,
        _home,
      }.toList(growable: false);
      if (!_tabs.contains(_selectedTab)) _selectedTab = _home;
    });
    context.read<FeedBloc>().add(
      _selectedTab == _home
          ? FetchPersonalizedFeedEvent(interests)
          : FetchFeedByCategoryEvent(category: _selectedTab),
    );
  }

  void _selectTab(String tab) {
    if (_selectedTab == tab) return;
    setState(() {
      _selectedTab = tab;
      _menuSection = tab == _home ? null : tab;
    });
    context.read<FeedBloc>().add(
      tab == _home
          ? FetchPersonalizedFeedEvent(_interests)
          : FetchFeedByCategoryEvent(category: tab),
    );
  }

  static String? _normalizedSection(String? section) {
    final normalized = section?.trim();
    return normalized == null || normalized.isEmpty || normalized == _home
        ? null
        : normalized;
  }

  Future<void> _refresh() async {
    context.read<FeedBloc>().add(
      _selectedTab == _home
          ? FetchPersonalizedFeedEvent(_interests)
          : FetchFeedByCategoryEvent(category: _selectedTab),
    );
    await context.read<FeedBloc>().stream.firstWhere(
      (state) =>
          state is FeedLoaded || state is FeedEmpty || state is FeedError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: theme.scaffoldBackgroundColor,
          ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                _TopBar(
                  onSearch: () => context.pushNamed(AppRoutes.search),
                  onMenu: () => AppDrawerScope.open(context),
                ),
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
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: search — logo — menu
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onSearch, required this.onMenu});

  final VoidCallback onSearch;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          _RoundIconButton(icon: Icons.search, onTap: onSearch),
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
          _RoundIconButton(icon: Icons.menu, onTap: onMenu),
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
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: colors.onSurfaceVariant),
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
    final colors = Theme.of(context).colorScheme;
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
                color: selected ? AppColors.primary : colors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: selected ? Colors.white : colors.onSurfaceVariant,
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
    final colors = Theme.of(context).colorScheme;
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
              color: colors.onSurface,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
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
    final colors = Theme.of(context).colorScheme;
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
                  color: colors.onSurface,
                  fontSize: 14.5,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _relativeTime(article.publishedAt),
                style: TextStyle(
                  color: colors.onSurfaceVariant,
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
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: colors.onSurfaceVariant),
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
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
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
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

String _relativeTime(DateTime publishedAt) {
  final difference = DateTime.now().difference(publishedAt);
  if (difference.inMinutes < 60) return 'منذ ${difference.inMinutes} دقيقة';
  if (difference.inHours < 24) return 'منذ ${difference.inHours} ساعات';
  return 'منذ ${difference.inDays} يوم';
}
