import 'package:dio/dio.dart';
import '../models/article_model.dart';

abstract class FeedRemoteDataSource {
  Future<List<ArticleModel>> fetchArticles({int page = 1, int pageSize = 20});
  Future<List<ArticleModel>> fetchArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  });
  Future<ArticleModel> fetchArticleDetail(String articleId);
}

class FeedRemoteDataSourceImpl extends FeedRemoteDataSource {
  final Dio dio;
  static const String baseUrl =
      'https://api.example.com'; // Replace with actual API

  FeedRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ArticleModel>> fetchArticles({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/articles',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );

      final List<dynamic> data = response.data['articles'] ?? [];
      return data
          .map((json) => ArticleModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch articles: ${e.message}');
    }
  }

  @override
  Future<List<ArticleModel>> fetchArticlesByCategory({
    required String category,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/articles',
        queryParameters: {
          'category': category,
          'page': page,
          'pageSize': pageSize,
        },
      );

      final List<dynamic> data = response.data['articles'] ?? [];
      return data
          .map((json) => ArticleModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch articles by category: ${e.message}');
    }
  }

  @override
  Future<ArticleModel> fetchArticleDetail(String articleId) async {
    try {
      final response = await dio.get('$baseUrl/articles/$articleId');
      return ArticleModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception('Failed to fetch article detail: ${e.message}');
    }
  }
}
