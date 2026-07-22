import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';

class OpinionArticlesPage extends StatefulWidget {
  const OpinionArticlesPage({super.key});

  @override
  State<OpinionArticlesPage> createState() => _OpinionArticlesPageState();
}

class _OpinionArticlesPageState extends State<OpinionArticlesPage> {
  static const _topics = ['الكل', 'سياسة', 'اقتصاد', 'مجتمع'];
  String _selectedTopic = 'الكل';

  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(const FetchOpinionArticlesEvent());
  }

  void _selectTopic(String topic) {
    if (topic == _selectedTopic) return;
    setState(() => _selectedTopic = topic);
    context.read<FeedBloc>().add(
      FetchOpinionArticlesEvent(topic: topic == 'الكل' ? null : topic),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              _OpinionHeader(
                onSearch: () => context.pushNamed(AppRoutes.search),
                onMenu: () => AppDrawerScope.open(context),
              ),
              _TopicBar(
                topics: _topics,
                selected: _selectedTopic,
                onSelected: _selectTopic,
              ),
              Expanded(
                child: BlocBuilder<FeedBloc, FeedState>(
                  builder: (context, state) {
                    if (state is FeedLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }
                    if (state is FeedError) {
                      return _OpinionMessage(
                        icon: Icons.cloud_off_outlined,
                        text: state.message,
                        onRetry: () => context.read<FeedBloc>().add(
                          FetchOpinionArticlesEvent(
                            topic: _selectedTopic == 'الكل'
                                ? null
                                : _selectedTopic,
                          ),
                        ),
                      );
                    }
                    if (state is FeedEmpty) {
                      return const _OpinionMessage(
                        icon: Icons.edit_note_rounded,
                        text: 'لا توجد مقالات رأي في هذا القسم حالياً',
                      );
                    }
                    if (state is FeedLoaded) {
                      return RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () async {
                          final bloc = context.read<FeedBloc>();
                          bloc.add(
                            FetchOpinionArticlesEvent(
                              topic: _selectedTopic == 'الكل'
                                  ? null
                                  : _selectedTopic,
                            ),
                          );
                          await bloc.stream.firstWhere(
                            (next) => next is! FeedLoading,
                          );
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: state.articles.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                          itemBuilder: (context, index) => _OpinionArticleTile(
                            article: state.articles[index],
                            onTap: () => context.pushNamed(
                              AppRoutes.article,
                              pathParameters: {'id': state.articles[index].id},
                              extra: state.articles[index],
                            ),
                          ),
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
      ),
    );
  }
}

class _OpinionHeader extends StatelessWidget {
  const _OpinionHeader({required this.onSearch, required this.onMenu});

  final VoidCallback onSearch;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          _HeaderButton(icon: Icons.menu_rounded, onTap: onMenu),
          Expanded(
            child: Text(
              'مقالات الرأي',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: colors.onSurface,
              ),
            ),
          ),
          _HeaderButton(icon: Icons.search_rounded, onTap: onSearch),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: colors.onSurface, size: 23),
        ),
      ),
    );
  }
}

class _TopicBar extends StatelessWidget {
  const _TopicBar({
    required this.topics,
    required this.selected,
    required this.onSelected,
  });

  final List<String> topics;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: topics.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final topic = topics[index];
          final active = topic == selected;
          return ChoiceChip(
            label: Text(topic),
            selected: active,
            onSelected: (_) => onSelected(topic),
            showCheckmark: false,
            backgroundColor: colors.surfaceContainerHighest,
            selectedColor: AppColors.primary,
            side: BorderSide.none,
            labelStyle: TextStyle(
              color: active ? Colors.white : colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          );
        },
      ),
    );
  }
}

class _OpinionArticleTile extends StatelessWidget {
  const _OpinionArticleTile({required this.article, required this.onTap});

  final ArticleEntity article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AuthorAvatar(name: article.author),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.author,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16.5,
                      height: 1.45,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _relativeArabicTime(article.publishedAt),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final words = name.split(' ').where((word) => word.isNotEmpty).take(2);
    final initials = words.map((word) => word.characters.first).join('·');
    return Container(
      width: 55,
      height: 55,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFC89442), Color(0xFFA7282F)],
        ),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _OpinionMessage extends StatelessWidget {
  const _OpinionMessage({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: colors.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
          ],
        ),
      ),
    );
  }
}

String _relativeArabicTime(DateTime date) {
  final difference = DateTime.now().difference(date);
  if (difference.inMinutes < 60) return 'قبل ${difference.inMinutes} دقيقة';
  if (difference.inHours < 24) return 'قبل ${difference.inHours} ساعات';
  if (difference.inDays == 1) return 'أمس';
  return 'قبل ${difference.inDays} أيام';
}
