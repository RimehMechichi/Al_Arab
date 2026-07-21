import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core.dart';
import '../../domain/entities/article_entity.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<SearchBloc>().add(const LoadSearchPageEvent());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    context.read<SearchBloc>().add(SubmitSearchEvent(query));
    FocusScope.of(context).unfocus();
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
              _SearchHeader(onBack: () => context.pop()),
              _SearchField(controller: _controller, onSubmitted: _submit),
              Expanded(
                child: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (state is SearchLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }
                    if (state is SearchFailure) {
                      return _SearchMessage(
                        icon: Icons.cloud_off_outlined,
                        text: 'تعذر إتمام البحث',
                        action: () => context.read<SearchBloc>().add(
                          const LoadSearchPageEvent(),
                        ),
                      );
                    }
                    if (state is SearchReady) {
                      return _SearchBody(
                        recentQueries: state.recentQueries,
                        articles: state.suggestedArticles,
                        sectionTitle: 'مقالات مقترحة',
                        onQueryTap: _submit,
                        onClearHistory: () => context.read<SearchBloc>().add(
                          const ClearSearchHistoryEvent(),
                        ),
                      );
                    }
                    if (state is SearchResults) {
                      if (state.articles.isEmpty) {
                        return _SearchBody(
                          recentQueries: state.recentQueries,
                          articles: const [],
                          sectionTitle: 'نتائج البحث',
                          emptyText: 'لا توجد نتائج لـ «${state.query}»',
                          onQueryTap: _submit,
                          onClearHistory: () => context.read<SearchBloc>().add(
                            const ClearSearchHistoryEvent(),
                          ),
                        );
                      }
                      return _SearchBody(
                        recentQueries: state.recentQueries,
                        articles: state.articles,
                        sectionTitle: 'نتائج البحث (${state.articles.length})',
                        onQueryTap: _submit,
                        onClearHistory: () => context.read<SearchBloc>().add(
                          const ClearSearchHistoryEvent(),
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

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 42),
          Expanded(
            child: Text(
              'بحث',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: colors.onSurface,
              ),
            ),
          ),
          IconButton.filledTonal(
            onPressed: onBack,
            style: IconButton.styleFrom(
              backgroundColor: colors.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            icon: const Icon(Icons.arrow_forward, size: 20),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: 'ابحث عن خبر، كاتب، أو موضوع...',
          filled: true,
          fillColor: colors.surfaceContainerHighest,
          prefixIcon: IconButton(
            onPressed: () => onSubmitted(controller.text),
            icon: const Icon(Icons.search_rounded, color: Color(0xFF5268B5)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({
    required this.recentQueries,
    required this.articles,
    required this.sectionTitle,
    required this.onQueryTap,
    required this.onClearHistory,
    this.emptyText,
  });

  final List<String> recentQueries;
  final List<ArticleEntity> articles;
  final String sectionTitle;
  final String? emptyText;
  final ValueChanged<String> onQueryTap;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        if (recentQueries.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'عمليات بحث رائجة',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: onClearHistory,
                child: const Text('مسح', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: recentQueries
                .map(
                  (query) => ActionChip(
                    label: Text(query),
                    onPressed: () => onQueryTap(query),
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.outlineVariant),
                    shape: const StadiumBorder(),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 28),
        ],
        Text(
          sectionTitle,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Divider(color: colors.outlineVariant),
        if (emptyText != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 42),
            child: Text(
              emptyText!,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
            ),
          )
        else
          ...articles.map((article) => _SearchArticleTile(article: article)),
      ],
    );
  }
}

class _SearchArticleTile extends StatelessWidget {
  const _SearchArticleTile({required this.article});

  final ArticleEntity article;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => context.pushNamed(
        AppRoutes.article,
        pathParameters: {'id': article.id},
        extra: article,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.category,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    article.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.author,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 94,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFF2C1C1B),
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF4B2B29), Color(0xFF1E1514)],
                ),
              ),
              child: const Icon(
                Icons.article_outlined,
                color: Color(0x66FFFFFF),
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
    required this.icon,
    required this.text,
    required this.action,
  });

  final IconData icon;
  final String text;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 54, color: colors.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(text),
          TextButton(onPressed: action, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}
