import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../models/education_category_model.dart';
import '../models/education_article_model.dart';

class EducationProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<EducationCategoryModel> _categories = [];
  List<EducationArticleModel> _articles = [];
  List<EducationArticleModel> _bookmarkedArticles = [];
  EducationArticleModel? _selectedArticle;
  bool _isLoading = false;
  String? _error;

  List<EducationCategoryModel> get categories => _categories;
  List<EducationArticleModel> get articles => _articles;
  List<EducationArticleModel> get bookmarkedArticles => _bookmarkedArticles;
  EducationArticleModel? get selectedArticle => _selectedArticle;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCategories() async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.educationCategories);

      if (response.data['success']) {
        _categories = (response.data['data'] as List)
            .map((json) => EducationCategoryModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> fetchArticles({String? categoryId}) async {
    _setLoading(true);
    try {
      final response = categoryId != null
          ? await _apiClient.get(ApiEndpoints.categoryArticles(categoryId))
          : await _apiClient.get(ApiEndpoints.educationArticles);

      if (response.data['success']) {
        _articles = (response.data['data'] as List)
            .map((json) => EducationArticleModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> fetchArticleById(String articleId) async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.articleDetail(articleId));

      if (response.data['success']) {
        _selectedArticle = EducationArticleModel.fromJson(response.data['data']);
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> searchArticles(String query) async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(
        ApiEndpoints.searchArticles,
        queryParameters: {'q': query},
      );

      if (response.data['success']) {
        _articles = (response.data['data'] as List)
            .map((json) => EducationArticleModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<bool> toggleBookmark(String articleId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.bookmarks,
        data: {'article_id': articleId},
      );

      if (response.data['success']) {
        final isBookmarked = response.data['data']['bookmarked'];

        // Update article in list
        final index = _articles.indexWhere((a) => a.id == articleId);
        if (index != -1) {
          _articles[index] = EducationArticleModel.fromJson({
            ..._articles[index].toJson(),
            'is_bookmarked': isBookmarked,
          });
        }

        // Update selected article
        if (_selectedArticle?.id == articleId) {
          _selectedArticle = EducationArticleModel.fromJson({
            ..._selectedArticle!.toJson(),
            'is_bookmarked': isBookmarked,
          });
        }

        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<void> fetchBookmarkedArticles() async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.bookmarks);

      if (response.data['success']) {
        _bookmarkedArticles = (response.data['data'] as List)
            .map((json) => EducationArticleModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }
}

extension on EducationArticleModel {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'title': title,
      'content': content,
      'thumbnail': thumbnail,
      'author': author,
      'read_time': readTime,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_bookmarked': isBookmarked,
      'category_name': categoryName,
    };
  }
}