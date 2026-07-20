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
  bool _liked = false;

  void _toggleLike() {
    setState(() => _liked = !_liked);
    // Bookmark state is kept in sync with "إعجاب" until a dedicated like
    // event exists on FeedBloc — swap this for a real LikeArticleEvent
    // once the backend supports it.
    context.read<FeedBloc>().add(ToggleBookmarkEvent(
      articleId: widget.article.id,
      isBookmarked: _liked,
    ));
  }

  Future<void> _share() => SharePlus.instance.share(
    ShareParams(text: '${widget.article.title}\n\n${widget.article.description}'),
  );

  void _openComments() {
    // Hook this up to your comments sheet / page.
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final date = _formatArticleDate(article.publishedAt);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: false,
                  expandedHeight: 300,
                  backgroundColor: AppColors.primaryDark,
                  automaticallyImplyLeading: false,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        article.imageUrl.isEmpty
                            ? const _ImageFallback()
                            : Image.network(
                                article.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const _ImageFallback(),
                              ),
                        Positioned(
                          top: 54,
                          right: 16,
                          child: _CircleIconButton(
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        Positioned(
                          top: 54,
                          left: 16,
                          child: _CircleIconButton(
                            icon: Icons.send_outlined,
                            onTap: _share,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
                  sliver: SliverList.list(children: [
                    Text(
                      article.category,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      article.title,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 25,
                        height: 1.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.accent,
                        child: Text(
                          _authorInitials(article.author),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.author.isEmpty ? 'صحيفة العرب' : article.author,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$date · 5 دقائق قراءة',
                              style: const TextStyle(color: AppColors.textHint, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 22),
                    if (article.subtitle.isNotEmpty) ...[
                      Text(
                        article.subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      article.description.isEmpty ? article.subtitle : article.description,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16.5,
                        height: 1.9,
                      ),
                    ),
                  ]),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomActionBar(
                liked: _liked,
                bookmarked: _bookmarked,
                onShare: _share,
                onComment: _openComments,
                onLike: _toggleLike,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x66000000),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final bool liked;
  final bool bookmarked;
  final VoidCallback onShare;
  final VoidCallback onComment;
  final VoidCallback onLike;

  const _BottomActionBar({
    required this.liked,
    required this.bookmarked,
    required this.onShare,
    required this.onComment,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: _ActionPill(
                label: 'مشاركة',
                icon: Icons.ios_share,
                filled: false,
                onTap: onShare,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionPill(
                label: 'تعليق',
                icon: Icons.chat_bubble_outline,
                filled: false,
                onTap: onComment,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionPill(
                label: 'إعجاب',
                icon: liked ? Icons.thumb_up : Icons.thumb_up_outlined,
                filled: true,
                onTap: onLike,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _ActionPill({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.textPrimary : AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: filled ? Colors.white : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 16, color: filled ? Colors.white : AppColors.textPrimary),
            ],
          ),
        ),
      ),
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

String _authorInitials(String author) {
  if (author.trim().isEmpty) return 'ع';
  final parts = author.trim().split(RegExp(r'\s+'));
  if (parts.length == 1) return parts.first.characters.first;
  return '${parts.first.characters.first}.${parts.last.characters.first}';
}

String _formatArticleDate(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);
  if (difference.inHours < 24) return 'نُشر قبل ${difference.inHours} ساعات';
  if (difference.inDays < 7) return 'نُشر قبل ${difference.inDays} يوم';

  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}