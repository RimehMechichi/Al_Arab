import 'dart:io';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:path_provider/path_provider.dart';

import '../domain/issue.dart';

class IssueArchiveService {
  static const _origin = 'https://alarab.co.uk';
  final Dio _dio;

  IssueArchiveService({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(
          baseUrl: _origin,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {
            'Accept': 'text/html,application/xhtml+xml',
            'User-Agent': 'AlArab Flutter App/1.0',
          },
        ));

  Future<List<Issue>> fetchIssues({int page = 0}) async {
    final response = await _dio.get<String>(
      '/issue-archive',
      queryParameters: page == 0 ? null : {'page': page},
      options: Options(responseType: ResponseType.plain),
    );
    final document = html_parser.parse(response.data ?? '');
    final rows = document.querySelectorAll(
      '.views-infinite-scroll-content-wrapper .views-row',
    );
    final issues = <Issue>[];
    final seen = <String>{};

    for (final row in rows) {
      final link = row.querySelector('.views-field-title a') ?? row.querySelector('a');
      final image = row.querySelector('img');
      final href = link?.attributes['href'];
      final title = link?.text.trim() ?? '';
      final imagePath = image?.attributes['data-src'] ?? image?.attributes['src'];
      if (href == null || title.isEmpty || !seen.add(href)) continue;
      issues.add(Issue(
        title: title,
        pageUrl: _absoluteUrl(href),
        coverUrl: imagePath == null ? '' : _absoluteUrl(imagePath),
      ));
    }

    if (issues.isEmpty) {
      throw const FormatException('لم يتم العثور على أعداد في صفحة الأرشيف');
    }
    return issues;
  }

  Future<String> downloadIssue(
    Issue issue, {
    ProgressCallback? onReceiveProgress,
  }) async {
    final candidates = await _findPdfCandidates(issue);
    if (candidates.isEmpty) {
      throw const FormatException('لم يتم العثور على ملف PDF لهذا العدد');
    }
    final directory = await _downloadDirectory();
    await directory.create(recursive: true);
    final number = RegExp(r'/(\d+)_page_01')
        .firstMatch(Uri.tryParse(issue.coverUrl)?.path ?? '')?.group(1);
    final fileName = 'alarab-${number ?? issue.pageUrl.hashCode.abs()}.pdf';
    final destination = '${directory.path}${Platform.pathSeparator}$fileName';
    Object? lastError;
    for (final url in candidates) {
      try {
        await _dio.download(url, destination,
          onReceiveProgress: onReceiveProgress,
          deleteOnError: true,
          options: Options(headers: const {'Accept': 'application/pdf,*/*'}),
        );
        final file = File(destination);
        if (await file.exists() && await file.length() > 1000) {
          final reader = await file.open();
          final signature = await reader.read(5);
          await reader.close();
          if (String.fromCharCodes(signature) == '%PDF-') return destination;
        }
        if (await file.exists()) await file.delete();
      } catch (error) {
        lastError = error;
      }
    }
    throw Exception('تعذر تنزيل ملف العدد: $lastError');
  }

  Future<List<String>> _findPdfCandidates(Issue issue) async {
    final response = await _dio.get<String>(
      issue.pageUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final document = html_parser.parse(response.data ?? '');
    final candidates = <String>[];
    for (final element in document.querySelectorAll('a, iframe, embed, object')) {
      final value = element.attributes['href'] ?? element.attributes['src'];
      if (value != null && value.toLowerCase().contains('.pdf')) {
        candidates.add(_absoluteUrl(value));
      }
    }
    candidates.addAll(_inferredPdfUrls(issue));
    return candidates.toSet().toList();
  }

  List<String> _inferredPdfUrls(Issue issue) {
    final cover = Uri.tryParse(issue.coverUrl);
    final match = RegExp(r'/(\d+)_page_01').firstMatch(cover?.path ?? '');
    if (match == null || cover == null) return const [];
    final publicIndex = cover.path.indexOf('/public/');
    if (publicIndex < 0) return const [];
    final folder = cover.path.substring(publicIndex + '/public'.length);
    final slash = folder.lastIndexOf('/');
    final number = match.group(1);
    return ['$_origin/sites/default/files${folder.substring(0, slash + 1)}$number.pdf'];
  }

  Future<Directory> _downloadDirectory() async {
    try {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) return downloads;
    } catch (_) {
      // Some mobile platforms do not expose a public downloads directory.
    }
    return getApplicationDocumentsDirectory();
  }

  String _absoluteUrl(String value) => Uri.parse(_origin).resolve(value).toString();
}
