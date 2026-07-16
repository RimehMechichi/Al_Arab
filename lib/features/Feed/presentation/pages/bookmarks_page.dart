import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/core.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/article_card.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      title: const Text('الأخبار المحفوظة'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    body: BlocBuilder<FeedBloc, FeedState>(
      builder: (context, state) {
        final List<ArticleEntity> articles = state is FeedLoaded
            ? state.articles.where((article) => article.isBookmarked).toList()
            : const <ArticleEntity>[];
        if (articles.isEmpty) {
          return const _EmptyBookmarks();
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return ArticleCard(
              article: article,
              onTap: () => context.pushNamed(
                AppRoutes.article,
                pathParameters: {'id': article.id},
                extra: article,
              ),
              onBookmarkToggle: (value) => context.read<FeedBloc>().add(
                ToggleBookmarkEvent(articleId: article.id, isBookmarked: value),
              ),
            );
          },
        );
      },
    ),
  );
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bookmark_border, size: 72, color: AppColors.textHint),
          SizedBox(height: AppSpacing.md),
          Text('لا توجد أخبار محفوظة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text('اضغط على علامة الحفظ في أي خبر لتجده هنا',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    ),
  );
}
