import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../core/core.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';

class ArticleDetailPage extends StatefulWidget {
  final ArticleEntity article;

  const ArticleDetailPage({super.key, required this.article});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  late bool _bookmarked = widget.article.isBookmarked;
  double _fontScale = 1;

  void _toggleBookmark() {
    setState(() => _bookmarked = !_bookmarked);
    context.read<FeedBloc>().add(ToggleBookmarkEvent(
      articleId: widget.article.id,
      isBookmarked: _bookmarked,
    ));
  }

  Future<void> _share() => SharePlus.instance.share(
    ShareParams(text: '${widget.article.title}\n\n${widget.article.description}'),
  );

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final date = _formatArticleDate(article.publishedAt);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 280,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          actions: [
            IconButton(onPressed: _share, tooltip: 'مشاركة', icon: const Icon(Icons.share_outlined)),
            IconButton(
              onPressed: _toggleBookmark,
              tooltip: _bookmarked ? 'إزالة من المحفوظات' : 'حفظ الخبر',
              icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_border),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: article.imageUrl.isEmpty
                ? const _ImageFallback()
                : Image.network(article.imageUrl, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _ImageFallback()),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          sliver: SliverList.list(children: [
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(article.category, style: const TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 14),
            Text(article.title, style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface, fontSize: 27, height: 1.35,
              fontWeight: FontWeight.w800,
            )),
            if (article.subtitle.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(article.subtitle, style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 17, height: 1.6,
              )),
            ],
            const SizedBox(height: 18),
            Row(children: [
              const CircleAvatar(
                backgroundColor: AppColors.background,
                child: Icon(Icons.person_outline, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.author.isEmpty ? 'صحيفة العرب' : article.author),
                  Text(date, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                ],
              )),
              IconButton(
                onPressed: _fontScale <= .8 ? null : () => setState(() => _fontScale -= .1),
                icon: const Icon(Icons.text_decrease),
              ),
              IconButton(
                onPressed: _fontScale >= 1.4 ? null : () => setState(() => _fontScale += .1),
                icon: const Icon(Icons.text_increase),
              ),
            ]),
            const Divider(height: 36),
            Text(
              article.description.isEmpty ? article.subtitle : article.description,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18 * _fontScale, height: 1.9),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.primaryDark,
    child: Center(child: Icon(Icons.newspaper, size: 72, color: Colors.white38)),
  );
}

String _formatArticleDate(DateTime date) {
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year}، ${date.hour}:$minute';
}
