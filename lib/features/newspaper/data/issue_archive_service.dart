import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:path_provider/path_provider.dart';

import '../domain/issue.dart';

class IssueArchiveService {
  static const _origin = 'https://alarab.co.uk';
  static const _archivePath = '/issue-archive';

  final Dio _dio;

  IssueArchiveService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: _origin,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: const {
                'Accept': 'text/html,application/xhtml+xml',
                'User-Agent': 'AlArab Flutter App/1.0',
              },
            ),
          );

  /// Loads the live archive and falls back to the last successful response.
  Future<List<Issue>> fetchIssues({int page = 0}) async {
    try {
      final response = await _dio.get<String>(
        _archivePath,
        queryParameters: page == 0 ? null : {'page': page},
        options: Options(responseType: ResponseType.plain),
      );
      final issues = _parseIssues(response.data ?? '');
      if (issues.isEmpty) {
        throw const FormatException('لم يتم العثور على أعداد في صفحة الأرشيف');
      }
      if (page == 0) await _writeCache(issues);
      return _attachDownloadedFiles(issues);
    } catch (_) {
      final cachedIssues = await _readCache();
      if (cachedIssues.isEmpty) rethrow;
      return _attachDownloadedFiles(cachedIssues);
    }
  }

  Future<String> resolvePdfUrl(Issue issue) async {
    final candidates = await _findPdfCandidates(issue);
    if (candidates.isEmpty) {
      throw const FormatException('لم يتم العثور على ملف PDF لهذا العدد');
    }
    return candidates.first;
  }

  Future<String> downloadIssue(
    Issue issue, {
    ProgressCallback? onReceiveProgress,
  }) async {
    final existingPath = await localPdfPath(issue);
    if (existingPath != null) return existingPath;

    final candidates = await _findPdfCandidates(issue);
    if (candidates.isEmpty) {
      throw const FormatException('لم يتم العثور على ملف PDF لهذا العدد');
    }

    final directory = await _storageDirectory();
    final destination = _pathIn(directory, _fileName(issue));
    final partialPath = '$destination.part';
    Object? lastError;

    for (final url in candidates) {
      final partialFile = File(partialPath);
      try {
        if (await partialFile.exists()) await partialFile.delete();
        await _dio.download(
          url,
          partialPath,
          onReceiveProgress: onReceiveProgress,
          deleteOnError: true,
          options: Options(
            headers: const {'Accept': 'application/pdf,*/*'},
            followRedirects: true,
          ),
        );
        if (!await _isValidPdf(partialFile)) {
          throw const FormatException('الملف المستلم ليس ملف PDF صالحاً');
        }
        await partialFile.rename(destination);
        return destination;
      } catch (error) {
        lastError = error;
        if (await partialFile.exists()) await partialFile.delete();
      }
    }

    throw Exception('تعذر تنزيل ملف العدد: $lastError');
  }

  Future<String?> localPdfPath(Issue issue) async {
    final directory = await _storageDirectory();
    final file = File(_pathIn(directory, _fileName(issue)));
    return await _isValidPdf(file) ? file.path : null;
  }

  Future<void> deletePdf(Issue issue) async {
    final path = issue.localPdfPath ?? await localPdfPath(issue);
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  List<Issue> _parseIssues(String markup) {
    final document = html_parser.parse(markup);
    final rows = document.querySelectorAll(
      '.views-infinite-scroll-content-wrapper .views-row, '
      '.view-content .views-row',
    );
    final issues = <Issue>[];
    final seen = <String>{};

    for (final row in rows) {
      final link =
          row.querySelector('.views-field-title a') ?? row.querySelector('a');
      final image = row.querySelector('img');
      final href = link?.attributes['href'];
      final title = link?.text.trim() ?? '';
      final imagePath =
          image?.attributes['data-src'] ?? image?.attributes['src'];
      if (href == null || title.isEmpty) continue;
      final pageUrl = _absoluteUrl(href);
      if (!seen.add(pageUrl)) continue;
      issues.add(
        Issue(
          title: title,
          pageUrl: pageUrl,
          coverUrl: imagePath == null ? '' : _absoluteUrl(imagePath),
        ),
      );
    }
    return issues;
  }

  Future<List<Issue>> _attachDownloadedFiles(List<Issue> issues) async {
    return Future.wait(
      issues.map((issue) async {
        final path = await localPdfPath(issue);
        return issue.copyWith(localPdfPath: path);
      }),
    );
  }

  Future<List<String>> _findPdfCandidates(Issue issue) async {
    final candidates = <String>[];
    if (Uri.tryParse(issue.pageUrl)?.path.toLowerCase().endsWith('.pdf') ==
        true) {
      candidates.add(issue.pageUrl);
    }

    final response = await _dio.get<String>(
      issue.pageUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final document = html_parser.parse(response.data ?? '');
    for (final element in document.querySelectorAll(
      'a, iframe, embed, object',
    )) {
      final value =
          element.attributes['href'] ??
          element.attributes['src'] ??
          element.attributes['data'];
      if (value != null && value.toLowerCase().contains('.pdf')) {
        candidates.add(_absoluteUrl(value));
      }
    }
    candidates.addAll(_inferredPdfUrls(issue));
    return candidates.toSet().toList(growable: false);
  }

  List<String> _inferredPdfUrls(Issue issue) {
    final cover = Uri.tryParse(issue.coverUrl);
    final match = RegExp(r'/(\d+)_page_01').firstMatch(cover?.path ?? '');
    if (match == null || cover == null) return const [];
    final publicIndex = cover.path.indexOf('/public/');
    if (publicIndex < 0) return const [];
    final folder = cover.path.substring(publicIndex + '/public'.length);
    final slash = folder.lastIndexOf('/');
    if (slash < 0) return const [];
    final number = match.group(1);
    return [
      '$_origin/sites/default/files${folder.substring(0, slash + 1)}$number.pdf',
    ];
  }

  Future<void> _writeCache(List<Issue> issues) async {
    final file = await _cacheFile();
    await file.writeAsString(
      jsonEncode(issues.map((issue) => issue.toJson()).toList()),
      flush: true,
    );
  }

  Future<List<Issue>> _readCache() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return const [];
      final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
      return decoded
          .map((item) => Issue.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<File> _cacheFile() async {
    final directory = await _storageDirectory();
    return File(_pathIn(directory, 'archive.json'));
  }

  Future<Directory> _storageDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(_pathIn(documents, 'alarab_newspapers'));
    if (!await directory.exists()) await directory.create(recursive: true);
    return directory;
  }

  Future<bool> _isValidPdf(File file) async {
    if (!await file.exists() || await file.length() < 5) return false;
    final reader = await file.open();
    try {
      return String.fromCharCodes(await reader.read(5)) == '%PDF-';
    } finally {
      await reader.close();
    }
  }

  String _fileName(Issue issue) {
    final coverNumber = RegExp(
      r'/(\d+)_page_01',
    ).firstMatch(Uri.tryParse(issue.coverUrl)?.path ?? '')?.group(1);
    final pageSegment = Uri.tryParse(
      issue.pageUrl,
    )?.pathSegments.where((segment) => segment.isNotEmpty).lastOrNull;
    final identifier = (coverNumber ?? pageSegment ?? issue.title).replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '_',
    );
    return 'alarab-$identifier.pdf';
  }

  String _pathIn(Directory directory, String name) =>
      '${directory.path}${Platform.pathSeparator}$name';

  String _absoluteUrl(String value) =>
      Uri.parse(_origin).resolve(value.trim()).toString();
}

extension<T> on Iterable<T> {
  T? get lastOrNull => isEmpty ? null : last;
}
