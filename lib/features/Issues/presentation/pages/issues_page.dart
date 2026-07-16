import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/core.dart';
import '../../data/issue_archive_service.dart';
import '../../domain/issue.dart';

class IssuesPage extends StatefulWidget {
  const IssuesPage({super.key});

  @override
  State<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends State<IssuesPage> {
  final _service = IssueArchiveService();
  final Map<String, double> _downloadProgress = {};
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
    final opened = await launchUrl(
      Uri.parse(issue.pageUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح هذا العدد')),
      );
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
            _downloadProgress[issue.pageUrl] = total > 0 ? received / total : -1;
          });
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تنزيل العدد بنجاح\n$path')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تنزيل العدد: $error')),
      );
    } finally {
      if (mounted) setState(() => _downloadProgress.remove(issue.pageUrl));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('أرشيف الأعداد'),
      actions: [
        IconButton(
          onPressed: () => _refresh(),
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
        if (snapshot.hasError) {
          return _IssueError(onRetry: _refresh);
        }
        final issues = snapshot.data ?? const <Issue>[];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: .62,
            ),
            itemCount: issues.length,
            itemBuilder: (context, index) => _IssueCard(
              issue: issues[index],
              onTap: () => _openIssue(issues[index]),
              onDownload: () => _downloadIssue(issues[index]),
              downloadProgress: _downloadProgress[issues[index].pageUrl],
            ),
          ),
        );
      },
    ),
  );
}

class _IssueCard extends StatelessWidget {
  final Issue issue;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final double? downloadProgress;

  const _IssueCard({
    required this.issue,
    required this.onTap,
    required this.onDownload,
    required this.downloadProgress,
  });

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: issue.coverUrl.isEmpty
              ? const ColoredBox(
                  color: AppColors.primaryDark,
                  child: Icon(Icons.newspaper, color: Colors.white54, size: 50),
                )
              : Image.network(
                  issue.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.primaryDark,
                    child: Icon(Icons.broken_image_outlined, color: Colors.white54),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.sm, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs,
          ),
          child: Row(children: [
            Expanded(
              child: Text(
                issue.title,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
            if (downloadProgress != null)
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
                tooltip: 'تنزيل العدد',
                color: AppColors.primary,
                icon: const Icon(Icons.download_outlined),
              ),
          ]),
        ),
      ]),
    ),
  );
}

class _IssueError extends StatelessWidget {
  final Future<void> Function() onRetry;
  const _IssueError({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 60, color: AppColors.textHint),
        const SizedBox(height: AppSpacing.md),
        const Text('تعذر تحميل أرشيف الأعداد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.sm),
        const Text('تحقق من اتصال الإنترنت ثم حاول مرة أخرى', textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
      ]),
    ),
  );
}
