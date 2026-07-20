class Issue {
  final String title;
  final String pageUrl;
  final String coverUrl;
  final String? localPdfPath;

  const Issue({
    required this.title,
    required this.pageUrl,
    required this.coverUrl,
    this.localPdfPath,
  });

  bool get isDownloaded => localPdfPath != null;

  Issue copyWith({
    String? title,
    String? pageUrl,
    String? coverUrl,
    Object? localPdfPath = _unchanged,
  }) => Issue(
    title: title ?? this.title,
    pageUrl: pageUrl ?? this.pageUrl,
    coverUrl: coverUrl ?? this.coverUrl,
    localPdfPath: identical(localPdfPath, _unchanged)
        ? this.localPdfPath
        : localPdfPath as String?,
  );

  Map<String, String> toJson() => {
    'title': title,
    'pageUrl': pageUrl,
    'coverUrl': coverUrl,
  };

  factory Issue.fromJson(Map<String, dynamic> json) => Issue(
    title: json['title'] as String,
    pageUrl: json['pageUrl'] as String,
    coverUrl: json['coverUrl'] as String? ?? '',
  );
}

const _unchanged = Object();
