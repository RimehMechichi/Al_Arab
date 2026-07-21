import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../data/issue_archive_service.dart';
import '../../domain/issue.dart';
import 'pdf_viewer_page.dart';

class IssuesPage extends StatefulWidget {
  const IssuesPage({super.key});

  @override
  State<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends State<IssuesPage> {
  final _service = IssueArchiveService();
  final Map<String, double> _downloadProgress = {};
  final Set<String> _openingIssues = {};
  late Future<List<Issue>> _issues;

  @override
  void initState() {
    super.initState();
    _issues = _service.fetchIssues();
  }

  Future<void> _refresh() async {
    final request = _service.fetchIssues();
    setState(() => _issues = request);
    await request;
  }

  Future<void> _openIssue(Issue issue) async {
    if (_openingIssues.contains(issue.pageUrl)) return;
    setState(() => _openingIssues.add(issue.pageUrl));
    try {
      final remotePdfUrl = issue.isDownloaded
          ? null
          : await _service.resolvePdfUrl(issue);
      if (!mounted) return;
      final deleted = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PdfViewerPage(issue: issue, remotePdfUrl: remotePdfUrl),
        ),
      );
      if (deleted == true && mounted) {
        await _replaceIssue(issue.copyWith(localPdfPath: null));
        _showMessage('تم حذف العدد المحفوظ من الجهاز');
      }
    } catch (error) {
      _showMessage('تعذر فتح ملف العدد: $error');
    } finally {
      if (mounted) setState(() => _openingIssues.remove(issue.pageUrl));
    }
  }

  Future<void> _downloadIssue(Issue issue) async {
    if (_downloadProgress.containsKey(issue.pageUrl)) return;
    setState(() => _downloadProgress[issue.pageUrl] = 0);
    try {
      final path = await _service.downloadIssue(
        issue,
        onReceiveProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _downloadProgress[issue.pageUrl] = total > 0
                ? received / total
                : -1;
          });
        },
      );
      if (!mounted) return;
      final downloadedIssue = issue.copyWith(localPdfPath: path);
      await _replaceIssue(downloadedIssue);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم تنزيل العدد وأصبح متاحاً دون إنترنت'),
          action: SnackBarAction(
            label: 'فتح',
            onPressed: () => _openIssue(downloadedIssue),
          ),
        ),
      );
    } catch (error) {
      _showMessage('تعذر تنزيل العدد: $error');
    } finally {
      if (mounted) setState(() => _downloadProgress.remove(issue.pageUrl));
    }
  }

  Future<void> _replaceIssue(Issue replacement) async {
    final currentIssues = await _issues;
    final updatedIssues = currentIssues
        .map(
          (issue) => issue.pageUrl == replacement.pageUrl ? replacement : issue,
        )
        .toList(growable: false);
    if (mounted) setState(() => _issues = Future.value(updatedIssues));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('أرشيف الأعداد'),
      actions: [
        IconButton(
          onPressed: _refresh,
          tooltip: 'تحديث',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<Issue>>(
      future: _issues,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return _IssueError(onRetry: _refresh);

        final issues = snapshot.data ?? const <Issue>[];
        if (issues.isEmpty) {
          return const Center(child: Text('لا توجد أعداد متاحة حالياً'));
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 3
                  : 2;
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: .62,
                ),
                itemCount: issues.length,
                itemBuilder: (context, index) {
                  final issue = issues[index];
                  return _IssueCard(
                    issue: issue,
                    onOpen: () => _openIssue(issue),
                    onDownload: () => _downloadIssue(issue),
                    opening: _openingIssues.contains(issue.pageUrl),
                    downloadProgress: _downloadProgress[issue.pageUrl],
                  );
                },
              );
            },
          ),
        );
      },
    ),
  );
}

class _IssueCard extends StatelessWidget {
  final Issue issue;
  final VoidCallback onOpen;
  final VoidCallback onDownload;
  final bool opening;
  final double? downloadProgress;

  const _IssueCard({
    required this.issue,
    required this.onOpen,
    required this.onDownload,
    required this.opening,
    required this.downloadProgress,
  });

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: opening ? null : onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                issue.coverUrl.isEmpty
                    ? const _CoverFallback(icon: Icons.newspaper)
                    : Image.network(
                        issue.coverUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _CoverFallback(
                          icon: Icons.broken_image_outlined,
                        ),
                      ),
                if (issue.isDownloaded)
                  const PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.offline_pin,
                        color: Colors.green,
                        size: 26,
                      ),
                    ),
                  ),
                if (opening)
                  const ColoredBox(
                    color: Color(0x66000000),
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    issue.title,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
                if (issue.isDownloaded)
                  IconButton(
                    onPressed: opening ? null : onOpen,
                    tooltip: 'قراءة دون إنترنت',
                    color: Colors.green,
                    icon: const Icon(Icons.menu_book_outlined),
                  )
                else if (downloadProgress != null)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        value: downloadProgress! < 0 ? null : downloadProgress,
                      ),
                    ),
                  )
                else
                  IconButton(
                    onPressed: onDownload,
                    tooltip: 'تنزيل للقراءة دون إنترنت',
                    color: AppColors.primary,
                    icon: const Icon(Icons.download_outlined),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CoverFallback extends StatelessWidget {
  final IconData icon;

  const _CoverFallback({required this.icon});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.primaryDark,
    child: Icon(icon, color: Colors.white54, size: 50),
  );
}

class _IssueError extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _IssueError({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 60,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'تعذر تحميل أرشيف الأعداد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'اتصل بالإنترنت مرة واحدة لحفظ قائمة الأعداد على الجهاز.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    ),
  );
}
