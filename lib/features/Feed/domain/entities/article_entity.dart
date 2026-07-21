import 'package:equatable/equatable.dart';

class ArticleEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final String category;
  final String author;
  final DateTime publishedAt;
  final bool isBookmarked;
  final int viewCount;
  final List<String> tags;

  const ArticleEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.author,
    required this.publishedAt,
    this.isBookmarked = false,
    this.viewCount = 0,
    this.tags = const [],
  });

  // CopyWith method for immutable updates
  ArticleEntity copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? imageUrl,
    String? category,
    String? author,
    DateTime? publishedAt,
    bool? isBookmarked,
    int? viewCount,
    List<String>? tags,
  }) {
    return ArticleEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      author: author ?? this.author,
      publishedAt: publishedAt ?? this.publishedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      viewCount: viewCount ?? this.viewCount,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    description,
    imageUrl,
    category,
    author,
    publishedAt,
    isBookmarked,
    viewCount,
    tags,
  ];
}
