import 'package:hive/hive.dart';
import '../../domain/entities/article_entity.dart';

part 'article_model.g.dart';

@HiveType(typeId: 1)
class ArticleModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String subtitle;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final String imageUrl;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final String author;

  @HiveField(7)
  final DateTime publishedAt;

  @HiveField(8)
  final bool isBookmarked;

  @HiveField(9)
  final int viewCount;

  @HiveField(10)
  final List<String> tags;

  ArticleModel({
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

  /// Convert Model to Entity
  ArticleEntity toEntity() => ArticleEntity(
    id: id,
    title: title,
    subtitle: subtitle,
    description: description,
    imageUrl: imageUrl,
    category: category,
    author: author,
    publishedAt: publishedAt,
    isBookmarked: isBookmarked,
    viewCount: viewCount,
    tags: tags,
  );

  /// Create Model from Entity
  factory ArticleModel.fromEntity(ArticleEntity entity) => ArticleModel(
    id: entity.id,
    title: entity.title,
    subtitle: entity.subtitle,
    description: entity.description,
    imageUrl: entity.imageUrl,
    category: entity.category,
    author: entity.author,
    publishedAt: entity.publishedAt,
    isBookmarked: entity.isBookmarked,
    viewCount: entity.viewCount,
    tags: entity.tags,
  );

  /// Create Model from JSON
  factory ArticleModel.fromJson(Map<String, dynamic> json) => ArticleModel(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    subtitle: json['subtitle'] as String? ?? '',
    description: json['description'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    category: json['category'] as String? ?? '',
    author: json['author'] as String? ?? '',
    publishedAt: json['publishedAt'] != null
        ? DateTime.parse(json['publishedAt'] as String)
        : DateTime.now(),
    isBookmarked: json['isBookmarked'] as bool? ?? false,
    viewCount: json['viewCount'] as int? ?? 0,
    tags: (json['tags'] as List<dynamic>? ?? const [])
        .map((tag) => tag.toString())
        .toList(),
  );

  /// Convert Model to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'imageUrl': imageUrl,
    'category': category,
    'author': author,
    'publishedAt': publishedAt.toIso8601String(),
    'isBookmarked': isBookmarked,
    'viewCount': viewCount,
    'tags': tags,
  };

  /// CopyWith for updating model
  ArticleModel copyWith({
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
    return ArticleModel(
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
}
